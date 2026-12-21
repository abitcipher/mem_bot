defmodule MemBot.Request do
  @moduledoc """
  One user's request, as `c:MemBot.handle_request/2` gets it.

    * `:id`: the request's id (32 hex digits), to recognise a request the phone sent again, or
      to answer it later with `MemBot.answer/5`;
    * `:action` and `:data`: what the Mini App asks for;
    * `:sent_at`: when the phone says it sent the request. It comes from the message's signed
      id, so nobody on the way can change it, but it is read from the phone's clock, which the
      phone's owner may set to anything;
    * `:age_ms`: how long the request travelled, as each hand that carried it measured on its
      own clock (a wrong date on the phone does not change it). It is not signed;
    * `:received_at`: when the node received it, by its own clock. The node may hold requests
      while the service is away.

  The times are `nil` from an older `mem-botd` that does not send them.

  None of the three proves when something happened on the phone. A service that records it
  keeps its own time as well; `expected_sent_at/1` gives the time the other two point to,
  to compare `sent_at` with.
  """

  @enforce_keys [:id, :action, :data]
  defstruct [:id, :action, :data, :sent_at, :age_ms, :received_at]

  @type t :: %__MODULE__{
          id: String.t(),
          action: String.t(),
          data: term(),
          sent_at: DateTime.t() | nil,
          age_ms: non_neg_integer() | nil,
          received_at: DateTime.t() | nil
        }

  @doc """
  When the request was sent by the node's clock and the travel time: `received_at` minus
  `age_ms`, or `nil` when either is missing.

      iex> r = %MemBot.Request{id: "", action: "a", data: %{}, age_ms: 600_000,
      ...>   received_at: ~U[2026-12-21 10:10:00.000Z]}
      iex> MemBot.Request.expected_sent_at(r)
      ~U[2026-12-21 10:00:00.000Z]
  """
  @spec expected_sent_at(t()) :: DateTime.t() | nil
  def expected_sent_at(%__MODULE__{received_at: %DateTime{} = at, age_ms: age})
      when is_integer(age),
      do: DateTime.add(at, -age, :millisecond)

  def expected_sent_at(%__MODULE__{}), do: nil

  @doc false
  @spec from_message(map()) :: t()
  def from_message(%{"id" => id, "action" => action, "data" => data} = m) do
    %__MODULE__{
      id: id,
      action: action,
      data: data,
      sent_at: unix_ms(m["sent_at"]),
      age_ms: if(is_integer(m["age_ms"]) and m["age_ms"] >= 0, do: m["age_ms"]),
      received_at: unix_ms(m["received_at"])
    }
  end

  defp unix_ms(ms) when is_integer(ms) do
    case DateTime.from_unix(ms, :millisecond) do
      {:ok, at} -> at
      {:error, _} -> nil
    end
  end

  defp unix_ms(_), do: nil
end
