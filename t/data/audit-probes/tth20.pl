print join("|", split(/,/, "a,b,,c,,")), " ", scalar(my @a = split(/,/, "a,b,,c,,")), " ", join("|", split(/,/, "a,b,,c,,", -1)), " ", join("|", split(/,/, "a,b,c", 2)), "\n";
