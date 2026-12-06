sub three { 3 } sub r { $_[0] ? (1, three()) : (three(), 2, 5) } print join(",", r(1), r(0)), "\n";
