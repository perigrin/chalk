sub t { my $f = shift; return "n" unless $f; $f->() } my @a = t(sub { () }); my @b = t(sub { (1, 2) }); print scalar(@a), scalar(@b), "\n";
