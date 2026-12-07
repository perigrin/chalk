use v5.36; sub pair($k, $v) { return ($k, $v) } my %h = (pair(a => 1), pair(b => 2)); say join ",", map { "$_$h{$_}" } sort keys %h;
