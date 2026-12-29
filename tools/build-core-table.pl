#!/usr/bin/env perl
# ABOUTME: Makes Chalk::Grammar::Perl::CoreTable of CORE.tpm: its declarations and its operators' levels.
# ABOUTME: Prints it; with --write, writes lib/Chalk/Grammar/Perl/CoreTable.pm.
#
#   perl -Ilib -It/bootstrap/lib tools/build-core-table.pl [--write]
#
# CORE.tpm is read with the tables committed now, which answer from the module
# this makes: one build behind. t/bootstrap/typed-perl/core-table.t fails until
# the module is what the tool makes with it. A lost or broken module comes back
# from git, never from here.
use 5.42.0;
use utf8;
use Chalk::Grammar::TypedPerl;
use TestPipeline qw(build_typed_perl_parser parse_declarations);

my $source = do { open my $fh, '<:utf8', 'lib/Chalk/Grammar/Perl/CORE.tpm' or die "CORE.tpm: $!\n"; local $/; <$fh> };
my @declared = grep { $_->{kind} eq 'sub' } parse_declarations( build_typed_perl_parser(), $source )->@*;

# A value as Perl: what it holds is strings, lists, records and undef, and a record's undef fields are left out.
my sub literal ($v) {
    return 'undef' if !defined $v;
    return '[' . join( ', ', map { __SUB__->($_) } $v->@* ) . ']' if ref $v eq 'ARRAY';
    return '{ ' . join( ', ', map { "$_ => " . __SUB__->( $v->{$_} ) } grep { defined $v->{$_} } sort keys $v->%* ) . ' }' if ref $v;
    return $v =~ /\A[0-9]\z/ ? $v : q(') . $v =~ s/([\\'])/\\$1/gr . q(');
}

my ( %rows, @order );
for my $d (@declared) {
    my $key = Chalk::Grammar::TypedPerl::fixity($d) . " $d->{name}";
    push @order, $key unless $rows{$key};
    push $rows{$key}->@*, literal( {
        attributes => { map { $_->{name} => $_->{value} // 1 } $d->{attributes}->@* },
        returns    => $d->{returns},
        params     => $d->{params} && [ map { { name => $_->{name}, type => $_->{type}, default => $_->{default},
            $_->{invocant} ? ( invocant => 1 ) : (), $_->{attributes}->@* ? ( bareword => 1 ) : () } } $d->{params}->@* ],
    } );
}
my $rows   = join '', map { '        ' . literal($_) . " => [\n" . join( '', map { "            $_,\n" } $rows{$_}->@* ) . "        ],\n" } @order;
my $levels = join '', map { '        ' . literal($_) . ",\n" } Chalk::Grammar::TypedPerl::levels( \@declared )->@*;

my $module = <<"MODULE";
# ABOUTME: What CORE.tpm declares of each builtin and operator, and the operators' precedence.
# ABOUTME: MADE BY tools/build-core-table.pl --write. Change CORE.tpm, never this file.
use 5.42.0;
use utf8;
use experimental 'class';

class Chalk::Grammar::Perl::CoreTable {
    # 'FIXITY NAME' => its declarations, in CORE.tpm's order. A type is a list of
    # its members, each a name or [name, the type in its brackets].
    my %DECLARED = (
$rows    );

    # The operators' levels, tightest first.
    my \@LEVELS = (
$levels    );

    # declared(\$name) -> the declarations of a builtin, or of an operator of that
    # fixity ('infix', 'prefix', 'postfix'); undef when CORE.tpm has none.
    sub declared ( \$name, \$fixity = 'named' ) { return \$DECLARED{"\$fixity \$name"} }

    sub levels () { return \\\@LEVELS }
}

1;
MODULE

if ( ( $ARGV[0] // '' ) ne '--write' ) { binmode STDOUT, ':utf8'; print $module; exit }
open my $out, '>:utf8', 'lib/Chalk/Grammar/Perl/CoreTable.pm' or die "CoreTable.pm: $!\n";
print $out $module;
close $out or die "CoreTable.pm: $!\n";
