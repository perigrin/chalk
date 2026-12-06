print pack("A3", "abcdef"), "|", pack("A5", "ab"), "|", pack("a5", "ab") =~ tr/\0/./r, "\n";
