my %h = (a => 1); my $s = join ',', $h{a}, $h{a}++, $h{a}; print "$s\n";
