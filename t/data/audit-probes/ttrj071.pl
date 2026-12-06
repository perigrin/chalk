sub t { my ($f, $x) = @_; return "n" if $x; ($f->(), $f->()) } my @a = t(sub { () }, 0); print scalar(@a), "\n";
