my @x = (1, 2); print join(",", "$x[1]", do { @x = reverse @x; "d" }, "$x[1]"), "\n";
