sub t { my ($f, $x) = @_; return "n" if $x; scalar($f->()) } my @a = t(sub { () }, 0); print scalar(@a), defined $a[0] ? "d" : "u", "\n";
