my %h; $h{1, 2} = "a"; $h{"1$;2"} .= "b"; print scalar(keys %h), values %h, "\n";
