sub three { 3 } sub r { do { (1, three()) } } print join(",", r()), "\n";
