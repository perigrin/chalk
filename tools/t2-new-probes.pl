#!/usr/bin/perl
# ABOUTME: Runs the IR audit's probes (t/data/audit-probes) through the LLVM builder that is being
# ABOUTME: written beside the one in use, and lli, against perl; prints each verdict and the counts.
#
#   PERL5_SON_LIB=... perl -Ilib -It/lib tools/t2-new-probes.pl [--jobs N] [--every N] [--out FILE] [NAME ...]
#
# SAME      printed what perl printed, and ended with its exit status
# REFUSED   a part of the program the new builder does not take, by name
# NO GRAPH  no graph of the program to build from (B::SoN's, or the loader's)
# LOUD      stopped with a message where perl did not
# WRONG     any other difference
# BROKE     the builder died in another way, or lli could not run what it made
# Exit 1 on any BROKE, and on a WRONG or LOUD that the builder in use (BASELINE.tsv) does not have.
use 5.42.0;
use utf8;
use Getopt::Long;
use Chalk::CodeGen::Harness::AuditProbe qw(probes read_baseline $DIR);
use Chalk::CodeGen::Harness::LLI;
use Chalk::Test::NewPath;
use Chalk::Test::Temp;

my ( $jobs, $every, $out ) = ( 2, 1, undef );
GetOptions( 'jobs=i' => \$jobs, 'every=i' => \$every, 'out=s' => \$out ) && $jobs > 0 && $every > 0
    or die "usage: $0 [--jobs N] [--every N] [--out FILE] [NAME ...]\n";
my $LLI   = Chalk::CodeGen::Harness::LLI->lli or die "$0: no lli\n";
my $LIMIT = 20;    # seconds, for each of perl, the builder and lli

my @files = @ARGV ? map { "$DIR/$_.pl" } @ARGV : probes();
@files = @files[ grep { $_ % $every == 0 } 0 .. $#files ];
-f $_ or die "$0: no probe $_\n" for @files;

sub one_line ($text) { return substr( $text =~ s/\s+/ /gr =~ s/\s+\z//r, 0, 160 ) }

sub verdict_of ($file) {
    my $source = do { open my $in, '<:raw', $file or die "$file: $!\n"; local $/; <$in> };
    my $text   = eval {
        local $SIG{ALRM} = sub { die "no module within $LIMIT s\n" };
        alarm $LIMIT;
        my $made = Chalk::Test::NewPath->new->text($source);
        alarm 0;
        $made;
    };
    alarm 0;
    if ( !defined $text ) {
        my $why = $@;
        return ( 'REFUSED',  $1 )             if $why =~ /\AT2: out of its slices \((.*)\)\s*\z/s;
        return ( 'NO GRAPH', one_line($why) ) if $why =~ /\A(?:load: |no graph of the program)/;
        return ( 'BROKE',    one_line($why) );
    }
    my ( $ll_fh, $ll ) = Chalk::Test::Temp->file('.ll');
    print $ll_fh $text;
    close $ll_fh;
    my ( $err_fh, $err ) = Chalk::Test::Temp->file('.err');
    my $want    = qx(timeout $LIMIT $^X $file 2>/dev/null </dev/null);
    my $want_st = $?;
    my $got     = qx(timeout $LIMIT $LLI $ll 2>$err </dev/null);
    my $got_st  = $?;
    unlink $ll;
    return ( 'SAME', '' ) if $got eq $want && $got_st == $want_st;
    my $said = one_line( join '', <$err_fh> );
    return ( 'BROKE', $said || "signal " . ( $got_st & 127 ) ) if $got_st & 127 || $said =~ /\A\S*lli\S*: /;
    return ( 'LOUD', $said ) if $got_st && !$want_st && length $said;
    return ( 'WRONG', one_line("got [$got] want [$want], status $got_st, perl's $want_st") );
}

# EACH CHILD TAKES EVERY $jobs-TH PROBE and writes its lines to a file of its own.
my @parts = map { ( Chalk::Test::Temp->file('.tsv') )[1] } 1 .. $jobs;
for my $child ( 0 .. $jobs - 1 ) {
    my $pid = fork // die "$0: fork: $!\n";
    next if $pid;
    open my $part, '>:utf8', $parts[$child] or die "$0: $!\n";
    for my $i ( grep { $_ % $jobs == $child } 0 .. $#files ) {
        my $name = $files[$i] =~ s{.*/}{}r =~ s/\.pl\z//r;
        say $part join "\t", $name, verdict_of( $files[$i] );
    }
    close $part or die "$0: $!\n";
    exit 0;
}
my $failed = 0;
while ( wait != -1 ) { $failed ||= $? }

my @lines = sort map { open my $in, '<:utf8', $_ or die "$0: $!\n"; <$in> } @parts;
unlink @parts;
die "$0: a child ended early: " . @lines . ' verdicts of ' . @files . "\n" if $failed || @lines != @files;

binmode STDOUT, ':utf8';
if ( defined $out ) {
    open my $to, '>:utf8', $out or die "$0: $out: $!\n";
    print $to @lines;
    close $to or die "$0: $out: $!\n";
}
else { print @lines }

my $baseline = read_baseline();
my ( %count, %refused, $bad );
for my $line (@lines) {
    chomp( my ( $name, $verdict, $why ) = split /\t/, $line, 3 );
    $count{$verdict}++;
    $refused{$why}++ if $verdict eq 'REFUSED';
    $bad = true      if $verdict eq 'BROKE' || $verdict =~ /\A(?:WRONG|LOUD)\z/ && ( $baseline->{$name} // [''] )->[0] ne $verdict;
}
say join ' ', map { "$_=$count{$_}" } sort keys %count;
my @most = sort { $refused{$b} <=> $refused{$a} || $a cmp $b } keys %refused;
say sprintf '%6d %s', $refused{$_}, $_ for @most[ 0 .. ( $#most < 9 ? $#most : 9 ) ];
exit( $bad ? 1 : 0 );
