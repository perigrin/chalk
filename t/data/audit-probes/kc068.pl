my %h; my $r = \$h{a}{b}; $$r = 1; print join(',', keys %h), " $h{a}{b}\n";
