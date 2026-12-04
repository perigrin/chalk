my $x = 1; my $y = eval { $x++; die { code => 7 } }; print $x, defined $y ? "d" : "u", $@->{code}, "\n"; eval { die [1, 2] }; print scalar(@{$@}), "\n";
