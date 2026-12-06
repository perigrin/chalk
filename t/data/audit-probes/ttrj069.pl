sub t { my ($f, $x) = @_; return "n" if $x; my @r = $f->(); @r } my @a = t(sub { () }, 0); print scalar(@a), "\n";
