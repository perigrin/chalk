my $n = 9**9**9 / 9**9**9; print $n == $n ? "eq" : "ne", $n != $n ? "ne" : "eq", defined($n <=> $n) ? "d" : "u", $n < 1 ? "lt" : "nl", $n > 1 ? "gt" : "ng", "\n";
