my $x = "ab"; my $g = sub { my $v = \$_[0]; $x =~ s/a/z/; $$v // "u" }; print $g->($x), "\n";
