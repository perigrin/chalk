sub t { my ($o, $x) = @_; return "n" if $x; $o->m } package O { sub m { (1, 2, 3) } } my @a = t("O", 0); my $s = t("O", 0); print scalar(@a), $s, "\n";
