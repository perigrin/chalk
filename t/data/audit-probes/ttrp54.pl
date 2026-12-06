my $x = 1; BEGIN { $x = 5 } print defined $x ? $x : "u", "\n";
