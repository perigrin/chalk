my %x = (k => 1); local $x{k}; print "<", ($x{k}-- // "u"), ">\n";
