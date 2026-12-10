use v5.38; use experimental 'class'; class P { field $n = 3; method m ($h) { ($n = $h->{k})++; $n } } my %h = (k => 4); print P->new->m(\%h), " $h{k}\n";
