sub tail { my ($n, $acc) = @_; return $acc if $n == 0; @_ = ($n - 1, $acc + $n); goto &tail } sub cd { my $n = shift; return "go" unless $n; cd($n - 1) } print tail(1000, 0), cd(50), "\n";
