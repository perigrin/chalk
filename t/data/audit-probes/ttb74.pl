my @x = (1, 2); my @y = ($x[1], do { @x = reverse @x; "d" }); print "@y|@x\n";
