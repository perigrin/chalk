# ABOUTME: The largest group of subs that call each other, in the files given: a scan of their text, so approximate.
# ABOUTME: perl tools/count/groups.pl lib/Chalk/Target/LLVM/Builder.pm lib/Chalk/Target/LLVM/Builder/*.pm
use 5.42.0;
use utf8;

# A sub is known by its name alone: two of one name count as one.
my %text;
for my $file (@ARGV) {
    open my $in, '<', $file or die "$file: $!\n";
    my $name;
    while ( my $line = <$in> ) {
        $name = $1 if $line =~ /\A\s*(?:sub|method)\s+(\w+)/;
        next if !defined $name || $line =~ /\A\s*#/;
        $text{$name} .= $line =~ s/\s#.*//r =~ s/\A\s*(?:sub|method)\s+\w+//r;
    }
}

# Calls: ->name, name(...). (a hash key and a variable are not one)
my %calls;
for my $name ( keys %text ) {
    my %to = map { ( $_ => 1 ) } grep { exists $text{$_} } $text{$name} =~ /->(\w+)/g, $text{$name} =~ /(?<![\w>\$\@%:{&])(\w+)\s*\(/g;
    $calls{$name} = [ sort keys %to ];
}

sub reached ($from) {
    my ( %seen, @work );
    @work = $calls{$from}->@*;
    while ( defined( my $n = pop @work ) ) { push @work, $calls{$n}->@* if !$seen{$n}++ }
    return \%seen;
}
my %reach = map { ( $_ => reached($_) ) } keys %calls;
my @best;
for my $name ( sort keys %reach ) {
    my @group = grep { $reach{$name}{$_} && $reach{$_}{$name} } sort keys %reach;
    @best = @group if @group > @best;
}
printf "%d subs; the largest group that call each other: %d\n", scalar keys %text, scalar @best;
say join ' ', @best if @best && @best <= 20;
