my %h = (k => 5); my $v = delete $h{k}; $v++; $h{k} //= $v; print "$h{k}\n";
