# module TestBUI

export bui_import

using PyCall

function load_bui()
    name = "blenderui"
    try
        bui = pyimport(name)
        return (name, bui)
    catch err # PyCall.PyError
    end
    BUIPY_BUILD_DIR = ENV["BUIPY_BUILD_DIR"]
    sys = pyimport("sys")
    pushfirst!(sys."path", normpath(BUIPY_BUILD_DIR, "../bindings/python"))
    name = "bui"
    return (name, pyimport(name))
end

const loaded_state = Ref{Symbol}(:not_found)

function __init__()
    (loaded_name, bui) = load_bui()
    if loaded_name == "bui"
        loaded_state[] = :bui
    elseif loaded_name == "blenderui"
        loaded_state[] = :blenderui
    end
end

function bui_import(pkg)
    if loaded_state[] === :bui
        pyimport(pkg)
    elseif loaded_state[] === :blenderui
        target = replace(pkg, "bui" => "blenderui")
        pyimport(target)
    end
end

# module TestBUI
