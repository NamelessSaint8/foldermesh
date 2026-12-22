pub fn deliberate_complexity(bits: u32) -> u32 {
    let mut value = 0;
    if bits & 1 != 0 {
        value += 11;
    }
    if bits & 2 != 0 {
        value += 13;
    }
    if bits & 4 != 0 {
        value += 17;
    }
    if bits & 8 != 0 {
        value += 19;
    }
    if bits & 16 != 0 {
        value += 23;
    }
    if bits & 32 != 0 {
        value += 29;
    }
    if bits & 64 != 0 {
        value += 31;
    }
    if bits & 128 != 0 {
        value += 37;
    }
    if bits & 256 != 0 {
        value += 41;
    }
    if bits & 512 != 0 {
        value += 43;
    }
    if bits & 1024 != 0 {
        value += 47;
    }
    if bits & 2048 != 0 {
        value += 53;
    }
    if bits & 4096 != 0 {
        value += 59;
    }
    if bits & 8192 != 0 {
        value += 61;
    }
    value
}
