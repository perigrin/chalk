my %h = (k => 'ab'); my $n = $ENV{CHALK_NO_SUCH} // 7; (my $x = $h{k}) .= "-$n-"; print "$x $h{k}\n";
