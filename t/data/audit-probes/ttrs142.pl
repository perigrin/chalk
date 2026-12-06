sub three { 3 } sub r { if ($_[0]) { (1, three()) } else { (2, three(), 4) } } print join(",", r(1), r(0)), "\n";
