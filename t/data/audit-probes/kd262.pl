my %h = (ab => 1, cd => 2); for (keys %h) { s/a/A/ } print join(',', sort keys %h), "\n";
