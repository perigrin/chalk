use v5.38; use experimental 'class'; class P { field $n; method m ($h) { my $q = \($n = $h->{k}); $$q .= 'z'; $n } } my %h = (k => 'ab'); print P->new->m(\%h), " $h{k}\n";
