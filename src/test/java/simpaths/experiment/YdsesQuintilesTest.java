package simpaths.experiment;

import org.junit.jupiter.api.Test;
import org.mockito.Mockito;
import simpaths.model.BenefitUnit;
import simpaths.model.enums.Ydses_c5;

import java.util.ArrayList;
import java.util.EnumMap;
import java.util.List;
import java.util.Map;
import java.util.Random;

import static org.junit.jupiter.api.Assertions.*;

/**
 * The income quintiles (Ydses_c5) with many zero incomes: cut-offs from {@link SimPathsCollector#ydsesCutoffs} and
 * assignment by {@link BenefitUnit#ydsesQuintile}, both on the tie-broken income of
 * {@link BenefitUnit#ydsesRankingIncome}, as {@code yhhnb_asinh_jittered} in {@code 02_create_variables_<CC>.do}.
 */
public class YdsesQuintilesTest {

    private static final int N_UNITS = 2000;
    private static final double ZERO_INCOME_SHARE = 0.4;

    /** One simulated benefit unit: its adults, asinh income and this year's tie-break draw. */
    private record Unit(BenefitUnit benefitUnit, int adults, double incomeAsinh, double draw) {
        double rankingIncome() {
            return BenefitUnit.ydsesRankingIncome(incomeAsinh, draw);
        }
    }

    /**
     * Half singles, half couples. 40% of units have zero income, the others a positive income. With {@code jitter}
     * false every draw is 0, as before the tie-break.
     */
    private static List<Unit> population(boolean jitter) {
        Random random = new Random(20261201L);
        List<Unit> units = new ArrayList<>();
        for (int ii = 0; ii < N_UNITS; ii++) {
            int adults = (ii % 2 == 0) ? 1 : 2;
            double income = (random.nextDouble() < ZERO_INCOME_SHARE) ? 0.0 : 5.0 + 4.0 * random.nextDouble();
            double draw = jitter ? random.nextDouble() : 0.0;
            BenefitUnit benefitUnit = Mockito.mock(BenefitUnit.class);
            Mockito.when(benefitUnit.getNumberAdults()).thenReturn(adults);
            Mockito.when(benefitUnit.getYdsesRankingIncome()).thenReturn(BenefitUnit.ydsesRankingIncome(income, draw));
            units.add(new Unit(benefitUnit, adults, income, draw));
        }
        return units;
    }

    private static double[] cutoffs(List<Unit> units) {
        return SimPathsCollector.ydsesCutoffs(units.stream().map(Unit::benefitUnit).toList());
    }

    /** Adults per quintile, among all units or only those with zero income. */
    private static Map<Ydses_c5, Integer> adultsByQuintile(List<Unit> units, double[] cutoffs, boolean zeroIncomeOnly) {
        Map<Ydses_c5, Integer> counts = new EnumMap<>(Ydses_c5.class);
        for (Ydses_c5 quintile : Ydses_c5.values())
            counts.put(quintile, 0);
        for (Unit unit : units) {
            if (zeroIncomeOnly && unit.incomeAsinh() != 0.0)
                continue;
            Ydses_c5 quintile = BenefitUnit.ydsesQuintile(unit.rankingIncome(), cutoffs[0], cutoffs[1], cutoffs[2], cutoffs[3]);
            counts.merge(quintile, unit.adults(), Integer::sum);
        }
        return counts;
    }

    private static int total(Map<Ydses_c5, Integer> counts) {
        return counts.values().stream().mapToInt(Integer::intValue).sum();
    }

    @Test
    void tieBreakAddsLessThanItsScale() {
        assertEquals(3.0, BenefitUnit.ydsesRankingIncome(3.0, 0.0));
        double jittered = BenefitUnit.ydsesRankingIncome(3.0, 0.999999);
        assertTrue(jittered > 3.0 && jittered < 3.0 + BenefitUnit.YDSES_TIE_BREAK_SCALE);
    }

    @Test
    void withTieBreakZeroIncomesAreSplitBetweenQ1AndQ2() {
        List<Unit> units = population(true);
        double[] cutoffs = cutoffs(units);

        // P20 falls among the jittered zero incomes, not at 0
        assertTrue(cutoffs[0] > 0.0 && cutoffs[0] < BenefitUnit.YDSES_TIE_BREAK_SCALE, "P20 = " + cutoffs[0]);

        // every quintile holds about 20% of adults
        Map<Ydses_c5, Integer> all = adultsByQuintile(units, cutoffs, false);
        for (Ydses_c5 quintile : Ydses_c5.values())
            assertEquals(0.2, all.get(quintile) / (double) total(all), 0.01, quintile.name());

        // zero-income adults fill Q1 and the rest of them go to Q2: about half each, as 20% / 40%
        Map<Ydses_c5, Integer> zeros = adultsByQuintile(units, cutoffs, true);
        assertEquals(0.5, zeros.get(Ydses_c5.Q1) / (double) total(zeros), 0.03);
        assertEquals(total(zeros), zeros.get(Ydses_c5.Q1) + zeros.get(Ydses_c5.Q2));
    }

    @Test
    void withoutTieBreakEveryZeroIncomeIsInQ1() {
        // the behaviour the tie-break fixes (issue #242): P20 is 0, Q1 takes all zero incomes and Q2 only the rest
        List<Unit> units = population(false);
        double[] cutoffs = cutoffs(units);
        assertEquals(0.0, cutoffs[0]);

        Map<Ydses_c5, Integer> all = adultsByQuintile(units, cutoffs, false);
        Map<Ydses_c5, Integer> zeros = adultsByQuintile(units, cutoffs, true);
        assertEquals(total(zeros), zeros.get(Ydses_c5.Q1));
        assertTrue(all.get(Ydses_c5.Q1) / (double) total(all) > 0.35);
        assertTrue(all.get(Ydses_c5.Q2) / (double) total(all) < 0.05);
    }
}
