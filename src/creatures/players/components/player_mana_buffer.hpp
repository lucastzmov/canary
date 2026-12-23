/**
 * Canary - A free and open-source MMORPG server emulator
 * Copyright (©) 2019–present OpenTibiaBR <opentibiabr@outlook.com>
 * Repository: https://github.com/opentibiabr/canary
 * License: https://github.com/opentibiabr/canary/blob/main/LICENSE
 * Contributors: https://github.com/opentibiabr/canary/graphs/contributors
 * Website: https://docs.opentibiabr.com/
 */

#pragma once

#include <cstdint>
#include <optional>

// Mana Buffer (15.25) of the sorcerers and druids: a hit that would kill the player is paid with mana. The damage beyond the
// hit points costs ten times its amount (8 until the patch of July 7, 2026) and, at most once every 2 seconds, 25% of the
// maximum mana more. The player dies when the mana runs out.
class PlayerManaBuffer {
public:
	static constexpr int64_t OVERKILL_MULTIPLIER = 10;
	static constexpr int64_t EXTRA_COST_PERCENT = 25;
	static constexpr int64_t EXTRA_COST_INTERVAL = 2000;

	// Mana to pay for surviving the hit, or nothing when the hit does not kill or the mana is not enough.
	// ASSUMED(15.40): a hit equal to the hit points also counts, and the player is left with 1 hit point.
	std::optional<uint32_t> absorb(int64_t damage, int64_t health, uint32_t mana, uint32_t maxMana, int64_t now) {
		if (health <= 0 || damage < health) {
			return std::nullopt;
		}

		const bool extraCost = now >= m_nextExtraCost;
		int64_t cost = (damage - health) * OVERKILL_MULTIPLIER;
		if (extraCost) {
			cost += static_cast<int64_t>(maxMana) * EXTRA_COST_PERCENT / 100;
		}
		if (cost >= static_cast<int64_t>(mana)) {
			return std::nullopt;
		}

		if (extraCost) {
			m_nextExtraCost = now + EXTRA_COST_INTERVAL;
		}
		return static_cast<uint32_t>(cost);
	}

private:
	int64_t m_nextExtraCost = 0;
};
