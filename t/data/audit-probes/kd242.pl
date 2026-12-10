use v5.38; use experimental 'class'; class P { field $n; method m ($h) { ($n = $h->{k}) =~ tr/a/A/; chop($n = $h->{k}); $n } } my %h = (k => 'ab'); print P->new->m(\%h), " $h{k}\n";
