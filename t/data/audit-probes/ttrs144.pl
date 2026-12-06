sub three { 3 } sub r { eval { (1, three()) } } print join(",", r()), "\n";
