sub three { 3 } sub r { do { (three(), three()) } } print join(",", r()), "\n";
