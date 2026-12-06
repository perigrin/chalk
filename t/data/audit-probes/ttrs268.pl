sub l { return (3, 1, 2) } my @s = sort { $b <=> $a } l(); print "@s\n";
