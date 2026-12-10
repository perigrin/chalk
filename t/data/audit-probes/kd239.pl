use v5.38; use experimental 'class'; class P { field $n; method m ($r) { ($n = $$r) =~ s/a/A/; $n } } my $s = 'ab'; print P->new->m(\$s), " $s\n";
