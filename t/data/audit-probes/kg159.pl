sub f { return ('ab', undef) } for my $e (f()) { my $s = sprintf("<%s>", $e // 'z'); $e .= '!'; print "$s[$e]" } print "\n";
