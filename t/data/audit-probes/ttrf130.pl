my $x = "ab"; my $g = sub { my $v = \$_[0]; $x =~ tr/a/z/; $$v // "u" }; print $g->($x), "\n";
