sub t { my ($h, $x) = @_; return "n" if $x; return $h->{f}->() } my @a = t({f => sub { (1, 2) }}, 0); print scalar(@a), "\n";
