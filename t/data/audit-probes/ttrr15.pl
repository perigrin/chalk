sub is_pal { my $s = lc shift; $s =~ s/[^a-z0-9]//g; $s eq reverse $s } print join(",", map { is_pal($_) ? "y" : "n" } "A man, a plan, a canal: Panama", "hello", "", "Was it a car"), "\n";
