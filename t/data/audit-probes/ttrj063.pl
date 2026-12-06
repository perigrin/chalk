sub t { my ($n, $x) = @_; return "n" if $x; no strict "refs"; &$n() } sub e0 { () } my @a = t("e0", 0); print scalar(@a), "\n";
