using PyCall

function load_bui()
    try
        bui = pyimport("blenderui")
        return bui
    catch err # PyCall.PyError
    end
    BUIPY_BUILD_DIR = ENV["BUIPY_BUILD_DIR"]
    sys = pyimport("sys")
    pushfirst!(sys."path", normpath(BUIPY_BUILD_DIR, "../bindings/python"))
    return pyimport("bui")
end

bui = load_bui()
@info bui
