/**
 * Canary - A free and open-source MMORPG server emulator
 * Copyright (©) 2019–present OpenTibiaBR <opentibiabr@outlook.com>
 * Repository: https://github.com/opentibiabr/canary
 * License: https://github.com/opentibiabr/canary/blob/main/LICENSE
 * Contributors: https://github.com/opentibiabr/canary/graphs/contributors
 * Website: https://docs.opentibiabr.com/
 */

#include "creatures/players/components/player_mana_buffer.hpp"

TEST(PlayerManaBufferTest, IgnoresHitsThatDoNotKill) {
	PlayerManaBuffer buffer;
	EXPECT_FALSE(buffer.absorb(999, 1000, 50000, 50000, 10000).has_value());
}

TEST(PlayerManaBufferTest, OverkillCostsTenTimesPlusAQuarterOfTheMaximumMana) {
	PlayerManaBuffer buffer;
	EXPECT_EQ(100U * 10U + 5000U, buffer.absorb(1100, 1000, 20000, 20000, 10000).value());
}

TEST(PlayerManaBufferTest, ExtraCostOnlyOnceEveryTwoSeconds) {
	PlayerManaBuffer buffer;
	EXPECT_EQ(5010U, buffer.absorb(1001, 1000, 20000, 20000, 10000).value());
	EXPECT_EQ(10U, buffer.absorb(1001, 1000, 20000, 20000, 11999).value());
	EXPECT_EQ(5010U, buffer.absorb(1001, 1000, 20000, 20000, 12000).value());
}

TEST(PlayerManaBufferTest, DiesWhenTheManaRunsOut) {
	PlayerManaBuffer buffer;
	EXPECT_FALSE(buffer.absorb(1100, 1000, 6000, 20000, 10000).has_value());
	EXPECT_EQ(6000U, buffer.absorb(1100, 1000, 6001, 20000, 10000).value());
}

TEST(PlayerManaBufferTest, HugeHitsDoNotOverflow) {
	PlayerManaBuffer buffer;
	EXPECT_FALSE(buffer.absorb(4000000000LL, 1000, 100000, 100000, 10000).has_value());
}
