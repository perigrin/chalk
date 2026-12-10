our %G = (k => 'ab'); { local $G{k}; $G{k} .= 'z'; print "$G{k} "; } print "$G{k}\n";
