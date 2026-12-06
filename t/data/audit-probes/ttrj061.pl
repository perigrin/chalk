sub t { my ($o, $x) = @_; return "n" if $x; $o->m } package O { sub m { () } } my @a = t("O", 0); print scalar(@a), "\n";
