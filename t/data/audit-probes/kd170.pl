our %h = (a => 1, b => 2); sub g { my $v = delete local $h{a}; print "$v ", exists $h{a} ? 1 : 0 } g(); print " $h{a}\n";
