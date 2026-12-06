sub t { my $f = shift; return 0 unless $f; $f->() } print t(sub { 5 }), t(0), "\n";
