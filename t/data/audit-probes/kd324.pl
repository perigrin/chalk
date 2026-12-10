use v5.38; use experimental 'class'; class P { field $n; method m ($h) { ($n = $h->{k}) =~ s/a/A/; $n } } my %h = (k => 'ab'); print P->new->m(\%h), " $h{k}\n";
