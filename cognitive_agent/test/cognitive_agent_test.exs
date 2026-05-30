defmodule CognitiveAgentTest do
  use ExUnit.Case
  doctest CognitiveAgent

  test "greets the world" do
    assert CognitiveAgent.hello() == :world
  end
end
