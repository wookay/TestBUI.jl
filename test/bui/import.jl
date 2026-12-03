using Test
using TestBUI # bui_import
using PyCall

bui = bui_import("bui")
@test bui isa PyCall.PyObject
