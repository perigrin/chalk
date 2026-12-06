my $x = 1; my $v = eval { $_++ for defined $x; 1 }; print $v ? "v" : "died", "\n";
