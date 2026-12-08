my %h = (a => 1); my $r = eval { $h{a}++; die "x\n" if $h{a} > 1; 5 } // -1; print "$r $h{a}\n";
