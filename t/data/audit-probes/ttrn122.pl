print "a\tb\n" =~ tr/\t//, length("\0\0"), "\x00" eq "\0" ? "z" : "n", ord("\n"), ord("\cA"), "\n";
