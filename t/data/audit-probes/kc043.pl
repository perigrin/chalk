our %G = (k => 1); sub rd { $G{k} } { local $G{k} = 5; $G{k}++; print rd(), " "; } print "$G{k}\n";
