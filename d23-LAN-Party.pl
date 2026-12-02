#! /usr/bin/env perl
# Advent of Code 2024 Day 23 - LAN Party - complete solution
# https://adventofcode.com/2024/day/23
# https://gerikson.com/files/AoC2024/UNLICENSE
###########################################################
use Modern::Perl '2015';
# useful modules
use List::Util qw/sum reduce/;
use Data::Dump qw/dump/;
use Test::More;
use Time::HiRes qw/gettimeofday tv_interval/;
sub sec_to_hms;

my $start_time = [gettimeofday];
#### INIT - load input data from file into array

my $testing = 0;
my @input;
my $file = $testing ? 'test.txt' : 'input.txt';
open( my $fh, '<', "$file" );
while (<$fh>) { chomp; s/\r//gm; push @input, $_; }

### CODE
my $Map;
for my $line (@input) {
    my ( $c1, $c2 ) = $line =~ /^(..)-(..)$/;
    push @{ $Map->{$c1} }, $c2;
    push @{ $Map->{$c2} }, $c1;
}

my %seen;
my $ans;
for my $first ( keys %$Map ) {
    next unless $first =~ /^t/;
    for my $second ( @{ $Map->{$first} } ) {
        for my $third ( @{ $Map->{$second} } ) {
            next if ( !grep { $_ eq $first } @{ $Map->{$third} } );

            my @compare = sort( $first, $second, $third );
            if ( !$seen{ join( $;, @compare ) } ) {

                $ans->{1}++;
                $seen{ join( $;, @compare ) }++;
            } else {
                next;
            }

        }
    }
}

# part 2

sub intersect
{ # general code from https://perldoc.perl.org/perlfaq4#How-do-I-compute-the-difference-of-two-arrays?-How-do-I-compute-the-intersection-of-two-arrays?
    my ( $ary1, $ary2 ) = @_;

    my ( @union, @intersection, @difference );
    my %count = ();
    for my $el ( @$ary1, @$ary2 ) {
        $count{$el}++;
    }
    for my $el ( keys %count ) {
        push @union, $el;
        push @{ $count{$el} > 1 ? \@intersection : \@difference }, $el;
    }

    return @intersection;

}

# use Bron-Kerbosh to find cliques.
# Code adapted from /u/musifter: https://old.reddit.com/r/adventofcode/comments/1hkgj5b/2024_day_23_solutions/m3ej7tv/

sub recurse_bk {
    my ( $r, $p, $x ) = @_;    # result, possibles, excludes
    my @ret;

    return ( [@$r] )
        if ( !@$p and !@$x );    # P and X are both empty => we have a clique

    # try each possible vertex
    for my $v (@$p) {
        my @rUv  = ( @$r, $v );                  # Union of R and v
        my @pnNv = intersect( $p, $Map->{$v} );    # Intersect of P with neighbors of v
        my @xnNv = intersect( $x, $Map->{$v} );    # Intersect of X with neighbors of v

        push( @ret, recurse_bk( \@rUv, \@pnNv, \@xnNv ) );    # recurse and collect

        @$p = grep { $_ ne $v } @$p;    # symmetric difference P \ v
        @$x = ( @$x, $v );              # union v into excludes
    }
    return (@ret);
}

my $max_clique = reduce { ( @$b > @$a ) ? $b : $a } ( recurse_bk( [], [ keys %$Map ], [] ) );
$ans->{2} = join( ',', sort @$max_clique );

### FINALIZE - tests and run time
is( $ans->{1}, 1110, "Part 1: " . $ans->{1} );
is( $ans->{2},'ej,hm,ks,ms,ns,rb,rq,sc,so,un,vb,vd,wd', "Part 2: " . $ans->{2}
);
done_testing();
say sec_to_hms( tv_interval($start_time) );

### SUBS
sub sec_to_hms {
    my ($s) = @_;
    return sprintf("Duration: %02dh%02dm%02ds (%.3f ms)",
    int( $s/(3600) ), ($s/60) % 60, $s % 60, $s * 1000 );
}

###########################################################

=pod

=head3 Day 23: LAN Party

=encoding utf8

Last day of work before xmas and of course I have a customer call to deal with. I'll have to party with the LAN later. 

I<Completed 2026-12-01>.

Score: 1

Leaderboard completion time: 05m07s

=cut
