const _SKIP_PSYCHROMETRIC_WET_BULB = UInt32(1)

function _calculate_native!(inputs, outputs, count::Int, psychrometric::Bool)
    flags = psychrometric ? UInt32(0) : _SKIP_PSYCHROMETRIC_WET_BULB
    call_status = GC.@preserve inputs outputs begin
        ccall(
            (:lwbgt_calc_batch_ex_v1, liblwbgt),
            Cint,
            (Ptr{Input}, Ptr{Result}, Csize_t, UInt32),
            inputs,
            outputs,
            count,
            flags,
        )
    end
    call_status == 0 || throw(ErrorException(
        "lwbgt_calc_batch_ex_v1 rejected a valid wrapper call: $call_status",
    ))
    return outputs
end

"""
    calculate(input::Input; psychrometric=true) -> Result
    calculate(inputs::AbstractVector{Input}; psychrometric=true) -> Vector{Result}

Calculate one record or a vector of records through the versioned native FFI.
Solver failure is reported in `Result.status` and is not converted to an
exception. Set `psychrometric=false` to skip the psychrometric wet-bulb
calculation and return `-9999.0f0` for that field.
"""
function calculate(input::Input; psychrometric::Bool=true)
    native_input = Ref(input)
    native_output = Ref{Result}()
    _calculate_native!(native_input, native_output, 1, psychrometric)
    return native_output[]
end

"""
    calculate_batch(records; psychrometric=true) -> Vector{Result}

Calculate all `Input` records in one serial native batch call while preserving
their order. The input records are not mutated. An empty iterable returns an
empty result without calling the native kernel. Set `psychrometric=false` to
skip the psychrometric wet-bulb calculation for every record and return
`-9999.0f0` for that field.
"""
function calculate_batch(records; psychrometric::Bool=true)
    inputs = collect(Input, records)
    isempty(inputs) && return Result[]
    outputs = Vector{Result}(undef, length(inputs))
    _calculate_native!(inputs, outputs, length(inputs), psychrometric)
    return outputs
end

calculate(inputs::AbstractVector{Input}; psychrometric::Bool=true) =
    calculate_batch(inputs; psychrometric)

function _esat(temperature_k::Real, phase::Integer)
    return ccall(
        (:esat, liblwbgt),
        Cfloat,
        (Cdouble, Cint),
        Float64(temperature_k),
        Cint(phase),
    )
end

"""
    esat(temperature_k[, phase=0]) -> Float32
    esat(temperature_k; phase=0) -> Float32

Return the native saturation vapour pressure in hPa for a temperature in kelvin.
`phase == 0` selects liquid water and `phase == 1` selects ice. Use Julia
broadcasting, `esat.(temperatures)`, for arrays.
"""
esat(temperature_k::Real, phase::Integer) = _esat(temperature_k, phase)
esat(temperature_k::Real; phase::Integer=0) = _esat(temperature_k, phase)
