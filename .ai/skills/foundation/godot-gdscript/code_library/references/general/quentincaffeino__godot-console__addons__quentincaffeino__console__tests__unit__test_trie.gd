# Source:  https://github.com/quentincaffeino/godot-console/blob/ac72121244200a77b27335810a7a79024cc73d5f/addons/quentincaffeino/console/tests/unit/test_trie.gd
# Repo:    quentincaffeino/godot-console (star 678) | License: MIT | Collected: 2026-11-29
# Commit:  ac7212124420

extends "res://addons/gut/test.gd"

const Trie = preload("res://addons/quentincaffeino/console/src/Misc/Trie.gd")


func test_insert():
    var trie = Trie.new()
    trie.insert("key", "hello world")
    assert_true(trie.has("key"))


func test_has():
    var trie = Trie.new()
    trie.insert("key", "hello world")
    assert_false(trie.has("yek"))


func test_get():
    var trie = Trie.new()
    trie.insert("key", "hello world")
    assert_eq("hello world", trie.get("key"))
