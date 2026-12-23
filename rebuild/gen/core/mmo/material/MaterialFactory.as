// LATER: decompiled from the live material_materialservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.material
{
   import flash.events.EventDispatcher;
   import mmo.interfaces.ServiceContainer;
   import mmo.interfaces.material.IMaterialFactory;
   import mmo.interfaces.material.IMaterialService;
   import mmo.interfaces.material.MaterialTypes;
   import mmo.interfaces.material.antique.IAntiqueService;
   import mmo.interfaces.material.battlebackground.IBattleBackgroundService;
   import mmo.interfaces.material.battlebarrage.IBattleBarrageService;
   import mmo.interfaces.material.battlecardface.IBattleCardFaceService;
   import mmo.interfaces.material.battleloadingstyle.IBattleLoadingStyleService;
   import mmo.interfaces.material.buddomainitem.IBudDomainItemService;
   import mmo.interfaces.material.chatbubble.IChatBubbleService;
   import mmo.interfaces.material.chatemoji.IChatEmojiService;
   import mmo.interfaces.material.clothes.IClothesService;
   import mmo.interfaces.material.discountcard.IDiscountCardService;
   import mmo.interfaces.material.equipment4pet.IEquipment4PetItemService;
   import mmo.interfaces.material.fish.IFishService;
   import mmo.interfaces.material.fishitem.IFishItemService;
   import mmo.interfaces.material.flower.IFlowerService;
   import mmo.interfaces.material.fossil.IFossilService;
   import mmo.interfaces.material.friendshipcollection.IFriendshipCollectionService;
   import mmo.interfaces.material.furniture.IFurnitureService;
   import mmo.interfaces.material.guardstone.IGuardStoneService;
   import mmo.interfaces.material.homelanditems.IHomelandItemService;
   import mmo.interfaces.material.item.IItemService;
   import mmo.interfaces.material.legend.ILegendItemService;
   import mmo.interfaces.material.materialcount.IMaterialCountService;
   import mmo.interfaces.material.money.IMoneyService;
   import mmo.interfaces.material.mood.IMoodCardService;
   import mmo.interfaces.material.nnamecard.INNameCardService;
   import mmo.interfaces.material.noblescore.INobleScoreService;
   import mmo.interfaces.material.openablepackage.IOpenablePackageService;
   import mmo.interfaces.material.pack.IPackService;
   import mmo.interfaces.material.petegg.IPetEggService;
   import mmo.interfaces.material.petexppool.IPetExpPoolService;
   import mmo.interfaces.material.plant.IPlantService;
   import mmo.interfaces.material.plantitem.IPlantItemService;
   import mmo.interfaces.material.plantseed.IPlantSeedService;
   import mmo.interfaces.material.rideitemcard.IRideItemCardService;
   import mmo.interfaces.material.ridepetcard.IRidePetCardService;
   import mmo.interfaces.material.ridesealcard.IRideSealCardService;
   import mmo.interfaces.material.shootcard.IShootCardService;
   import mmo.interfaces.material.stargod.IStarGodItemService;
   import mmo.interfaces.material.usercardskin.IUserCardSkinService;
   
   public class MaterialFactory extends EventDispatcher implements IMaterialFactory
   {
      
      public function MaterialFactory()
      {
         super();
      }
      
      public function getService(param1:int) : IMaterialService
      {
         var _loc2_:IMaterialService = null;
         switch(param1)
         {
            case MaterialTypes.TYPE_STARGOD:
            case MaterialTypes.TYPE_STARGOD_NEW:
               _loc2_ = ServiceContainer.getService(IStarGodItemService);
               break;
            case MaterialTypes.CLOTHES:
               _loc2_ = ServiceContainer.getService(IClothesService);
               break;
            case MaterialTypes.ITEM:
               _loc2_ = ServiceContainer.getService(IItemService);
               break;
            case MaterialTypes.SHOOT_CARD:
               _loc2_ = ServiceContainer.getService(IShootCardService);
               break;
            case MaterialTypes.MONEY:
               _loc2_ = ServiceContainer.getService(IMoneyService);
               break;
            case MaterialTypes.PET_EGG:
               _loc2_ = ServiceContainer.getService(IPetEggService);
               break;
            case MaterialTypes.MATERIAL_COUNT:
               _loc2_ = ServiceContainer.getService(IMaterialCountService);
               break;
            case MaterialTypes.PLANT_ITEM:
               _loc2_ = ServiceContainer.getService(IPlantItemService);
               break;
            case MaterialTypes.PLANT_SEED:
               _loc2_ = ServiceContainer.getService(IPlantSeedService);
               break;
            case MaterialTypes.PLANT:
               _loc2_ = ServiceContainer.getService(IPlantService);
               break;
            case MaterialTypes.TYPE_PACK:
               _loc2_ = ServiceContainer.getService(IPackService);
               break;
            case MaterialTypes.FISH:
               _loc2_ = ServiceContainer.getService(IFishService);
               break;
            case MaterialTypes.FISH_ITEM:
               _loc2_ = ServiceContainer.getService(IFishItemService);
               break;
            case MaterialTypes.TYPE_FAMILY:
               _loc2_ = ServiceContainer.getService("FamilyItemService");
               break;
            case MaterialTypes.RIDE_CARD:
               _loc2_ = ServiceContainer.getService("RideCardService");
               break;
            case MaterialTypes.FURNITURE:
               _loc2_ = ServiceContainer.getService(IFurnitureService);
               break;
            case MaterialTypes.DISCOUNT_CARD:
               _loc2_ = ServiceContainer.getService(IDiscountCardService);
               break;
            case MaterialTypes.MASTER_ITEM:
               _loc2_ = ServiceContainer.getService("MasterItemService");
               break;
            case MaterialTypes.FLOWER_ITEM:
               _loc2_ = ServiceContainer.getService(IFlowerService);
               break;
            case MaterialTypes.BUDDOMAIN_ITEM:
               _loc2_ = ServiceContainer.getService(IBudDomainItemService);
               break;
            case MaterialTypes.GOLDEN_FIGHT_TEAM_SCORE:
               _loc2_ = ServiceContainer.getService("GoldenTeamScoreService");
               break;
            case MaterialTypes.GUARD_STONE:
               _loc2_ = ServiceContainer.getService(IGuardStoneService);
               break;
            case MaterialTypes.RANDOM_GUARD_STONE:
               _loc2_ = ServiceContainer.getService("RandomGuardStoneService");
               break;
            case MaterialTypes.FOSSIL:
               _loc2_ = ServiceContainer.getService(IFossilService);
               break;
            case MaterialTypes.NICKNAMECARD:
               _loc2_ = ServiceContainer.getService(INNameCardService);
               break;
            case MaterialTypes.ANTIQUE:
               _loc2_ = ServiceContainer.getService(IAntiqueService);
               break;
            case MaterialTypes.MOOD_CARD:
               _loc2_ = ServiceContainer.getService(IMoodCardService);
               break;
            case MaterialTypes.NOBLE_SCORE:
               _loc2_ = ServiceContainer.getService(INobleScoreService);
               break;
            case MaterialTypes.FRIENDSHIP_COLLECTION:
               _loc2_ = ServiceContainer.getService(IFriendshipCollectionService);
               break;
            case MaterialTypes.HOMELAND_ITEM:
               _loc2_ = ServiceContainer.getService(IHomelandItemService);
               break;
            case MaterialTypes.EQUIPMENT4PET_ITEM:
               _loc2_ = ServiceContainer.getService(IEquipment4PetItemService);
               break;
            case MaterialTypes.LEAGUE_ITEM:
               _loc2_ = ServiceContainer.getService("LeagueItemService");
               break;
            case MaterialTypes.LEGEND_ITEM:
               _loc2_ = ServiceContainer.getService(ILegendItemService);
               break;
            case MaterialTypes.RIDE_ITEM_CARD:
               _loc2_ = ServiceContainer.getService(IRideItemCardService);
               break;
            case MaterialTypes.RIDE_PET_CARD:
               _loc2_ = ServiceContainer.getService(IRidePetCardService);
               break;
            case MaterialTypes.RIDE_SEAL_CARD:
               _loc2_ = ServiceContainer.getService(IRideSealCardService);
               break;
            case MaterialTypes.BATTLE_BARRAGE:
               _loc2_ = ServiceContainer.getService(IBattleBarrageService);
               break;
            case MaterialTypes.BATTLE_LOADING_STYLE:
               _loc2_ = ServiceContainer.getService(IBattleLoadingStyleService);
               break;
            case MaterialTypes.BATTLE_BACKGROUND:
               _loc2_ = ServiceContainer.getService(IBattleBackgroundService);
               break;
            case MaterialTypes.USERCARD_SKIN:
               _loc2_ = ServiceContainer.getService(IUserCardSkinService);
               break;
            case MaterialTypes.BATTLE_CARD_FACE:
               _loc2_ = ServiceContainer.getService(IBattleCardFaceService);
               break;
            case MaterialTypes.CHAT_BUBBLE:
               _loc2_ = ServiceContainer.getService(IChatBubbleService);
               break;
            case MaterialTypes.CHAT_EMOJI:
               _loc2_ = ServiceContainer.getService(IChatEmojiService);
               break;
            case MaterialTypes.TYPE_OPENABLE_PACK:
               _loc2_ = ServiceContainer.getService(IOpenablePackageService);
               break;
            case MaterialTypes.TYPE_EXP:
               _loc2_ = ServiceContainer.getService(IPetExpPoolService);
               break;
            default:
               _loc2_ = null;
         }
         return _loc2_;
      }
   }
}

