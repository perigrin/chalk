my %h = (k => undef); my $x; ($x = $h{k}) //= 'q'; print "$x ", defined $h{k} ? 1 : 0, "\n";
