my %h = (k => 'ab'); my ($x, $y) = ('', ''); my $c = @ARGV == 0; (($c ? $x : $y) = $h{k}) .= 'z'; print "$x|$y|$h{k}\n";
