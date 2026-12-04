my $x = "a\n"; sub f { chomp $_[0]; length $_[0] } print f($x), length($x), "\n";
