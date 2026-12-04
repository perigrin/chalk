use v5.38; use feature 'try'; no warnings; my $n = 0; try { $n++; die "x\n" } catch ($e) { $n += 10 } finally { $n += 100 } say $n;
