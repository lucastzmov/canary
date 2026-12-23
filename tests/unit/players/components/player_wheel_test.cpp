/**
 * Canary - A free and open-source MMORPG server emulator
 * Copyright (©) 2019–present OpenTibiaBR <opentibiabr@outlook.com>
 * Repository: https://github.com/opentibiabr/canary
 * License: https://github.com/opentibiabr/canary/blob/main/LICENSE
 * Contributors: https://github.com/opentibiabr/canary/graphs/contributors
 * Website: https://docs.opentibiabr.com/
 */

#include "creatures/players/player.hpp"
#include "items/item.hpp"
#include "creatures/players/components/wheel/player_wheel.hpp"
#include "creatures/players/components/wheel/wheel_gems.hpp"

#include "lib/logging/in_memory_logger.hpp"

class PlayerWheelTest : public ::testing::Test {
protected:
	static void SetUpTestSuite() {
		previousContainer = DI::getTestContainer();
		InMemoryLogger::install(injector);
		DI::setTestContainer(&injector);

		auto &items = Item::items.getItems();
		originalItemsSize = items.size();
		items.resize(std::max<size_t>(originalItemsSize, kShieldId + 1));
		originalShield = std::exchange(items[kShieldId], ItemType {});
		items[kShieldId].id = kShieldId;
		items[kShieldId].weaponType = WEAPON_SHIELD;
	}

	static void TearDownTestSuite() {
		auto &items = Item::items.getItems();
		items[kShieldId] = std::move(originalShield);
		items.resize(originalItemsSize);
		DI::setTestContainer(previousContainer);
	}

	// Shields are always equipped in the right hand slot.
	static void equipShield(const std::shared_ptr<Player> &player) {
		static_cast<Cylinder &>(*player).internalAddThing(CONST_SLOT_RIGHT, std::make_shared<Item>(kShieldId));
	}

private:
	static constexpr uint16_t kShieldId = 65002;
	inline static size_t originalItemsSize = 0;
	inline static ItemType originalShield {};
	inline static di::extension::injector<>* previousContainer = nullptr;
	inline static di::extension::injector<> injector {};
};

TEST_F(PlayerWheelTest, GiftOfLifeIsReadyAgainWhenTheCooldownEnds) {
	auto player = std::make_shared<Player>();
	auto &wheel = player->wheel();

	wheel.setGiftOfCooldown(2, false);
	wheel.decreaseGiftOfCooldown(1);
	EXPECT_EQ(1, wheel.getGiftOfCooldown());
	wheel.decreaseGiftOfCooldown(1);
	EXPECT_EQ(0, wheel.getGiftOfCooldown());
}

TEST_F(PlayerWheelTest, RevelationMasteryGemCountsOnce) {
	auto player = std::make_shared<Player>();
	auto &wheel = player->wheel();
	WheelModifierContext context(wheel, Vocation_t::VOCATION_SORCERER_CIP);

	// 150 points: below the 250 of the first stage
	context.addStrategies(WheelGemSupremeModifier_t::General_RevelationMastery_GiftOfLife, 0);
	context.executeStrategies();
	EXPECT_EQ(WheelStageEnum_t::NONE, wheel.getPlayerSliceStage("green"));

	// a second gem: 300 points
	context.resetStrategies();
	context.addStrategies(WheelGemSupremeModifier_t::General_RevelationMastery_GiftOfLife, 0);
	context.executeStrategies();
	EXPECT_EQ(WheelStageEnum_t::ONE, wheel.getPlayerSliceStage("green"));
}

TEST_F(PlayerWheelTest, ShieldDoublesTheDamageReductionOfCombatMastery) {
	auto player = std::make_shared<Player>();
	auto &wheel = player->wheel();
	wheel.setStage(WheelStage_t::COMBAT_MASTERY, 3);
	player->changeHealth(-player->getMaxHealth() / 2, false);

	// 50% of the health missing, 1% for every 10%
	EXPECT_DOUBLE_EQ(5.0, wheel.checkCombatMasteryTaken());
	equipShield(player);
	EXPECT_DOUBLE_EQ(10.0, wheel.checkCombatMasteryTaken());
}

TEST_F(PlayerWheelTest, ShieldDoublesBattleHealing) {
	auto player = std::make_shared<Player>();
	auto &wheel = player->wheel();
	wheel.setInstant(WheelInstant_t::BATTLE_HEALING, true);

	EXPECT_DOUBLE_EQ(10.0, wheel.checkBattleHealingBonus());
	equipShield(player);
	EXPECT_DOUBLE_EQ(20.0, wheel.checkBattleHealingBonus());
}
