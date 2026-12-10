use v5.38; use experimental 'class'; class P { field %h = (k => 'ab'); method m { for my $k (sort keys %h) { $h{$k} =~ tr/a-z/A-Z/; print "$h{$k} " } } } P->new->m; print "\n";
