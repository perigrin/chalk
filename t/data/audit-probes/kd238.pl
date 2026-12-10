use v5.38; use experimental 'class'; my %h = (k => 'ab'); class P { field $n; method m ($h) { ($n = $h->{k}) .= 'z'; $n } } print P->new->m(\%h), " $h{k}\n";
