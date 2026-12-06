sub f1 { 1 } print ref(\&f1), ref(main->can("f1")), ref(sub { }), "\n";
