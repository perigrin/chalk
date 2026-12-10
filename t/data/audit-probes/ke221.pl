use v5.38; use experimental 'class'; class P { field %h; method add ($k) { $h{$k}++; $h{$k} } } my $o = P->new; for my $k ('a', 'b', 'a') { print $o->add($k) } print "\n";
