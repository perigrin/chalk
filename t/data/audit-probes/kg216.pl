sub k { our $g = "xx"; my @l = ($g =~ s/x/y/r); scalar @l } print k(), "|\n";
