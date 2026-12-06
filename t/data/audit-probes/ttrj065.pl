sub t { my ($h, $x) = @_; return "n" if $x; $h->{f}->() } my @a = t({f => sub { () }}, 0); print scalar(@a), "\n";
