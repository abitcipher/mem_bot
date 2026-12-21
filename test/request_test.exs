defmodule MemBot.RequestTest do
  use ExUnit.Case, async: true
  doctest MemBot.Request

  alias MemBot.Request

  test "times that make no sense are left out" do
    r =
      Request.from_message(%{
        "id" => "",
        "action" => "a",
        "data" => %{},
        "age_ms" => -1,
        "sent_at" => "soon",
        "received_at" => 10 ** 20
      })

    assert %Request{sent_at: nil, age_ms: nil, received_at: nil} = r
    assert Request.expected_sent_at(r) == nil
  end
end
