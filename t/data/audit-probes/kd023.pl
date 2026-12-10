my %h = (k => 'ab'); my $x; pos($x = $h{k}) = 1; $x =~ /\G(.)/g; print "$1 $h{k}\n";
