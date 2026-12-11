our $g = "xx"; sub k { for my $i (1) { return ($g =~ s/x/y/r) } } my @l = k(); print scalar(@l), "[@l]|\n";
