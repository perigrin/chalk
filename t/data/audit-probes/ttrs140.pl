sub three { 3 } sub r { do { (three(), 1) } } print join(",", r()), "\n";
