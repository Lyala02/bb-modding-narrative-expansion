// Native flag/tag containers already serialize these scalar values.
::NarrativeExpansion.StateStore <- {
    function scope(_flags, _prefix = "") {
        return {
            function get(_key) { return _flags.get(_prefix + _key); },
            function set(_key, _value) {
                local type = typeof _value;
                if (type != "bool" && type != "integer" && type != "float" && type != "string")
                    throw "Narrative state must be a scalar: " + _key;
                _flags.set(_prefix + _key, _value);
            }
        };
    }
};
