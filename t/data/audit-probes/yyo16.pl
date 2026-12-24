use builtin qw(blessed reftype refaddr); my $o = bless [], "K"; print blessed($o), reftype($o), blessed([]) // "u", refaddr($o) == $o + 0 ? "addr" : "no", "\n";
