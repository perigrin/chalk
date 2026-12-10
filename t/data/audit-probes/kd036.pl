my %h = (k => 'ab'); our $Y = 'o'; sub g { (local $Y = $h{k}) .= 'z'; print "$Y $h{k}\n" } g(); print "$Y\n";
