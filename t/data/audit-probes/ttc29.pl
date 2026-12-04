my $o = bless {}, "P"; sub P::m { my ($s, $x) = @_; return "t" if $x; () } my @a = ($o->m(0), $o->m(1)); print scalar(@a), "\n";
