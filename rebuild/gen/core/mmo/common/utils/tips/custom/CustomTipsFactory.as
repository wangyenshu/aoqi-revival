// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import com.adobe.utils.StringUtil;
   
   public class CustomTipsFactory
   {
      
      private static var _inst:CustomTipsFactory;
      
      private const ObjTipsClsMap:Object = {
         "AvatarTipsHeadIconBorder":AvatarTipsHeadIconBorder,
         "AvatarTipsPoster":AvatarTipsPoster,
         "AvatarTipsSmallView":AvatarTipsSmallView,
         "AvatarTipsView":AvatarTipsView,
         "NickNameCardTipsView":NickNameCardTipsView,
         "ChatBubbleTipsView":ChatBubbleTipsView,
         "RobotShopClothesTipsView":RobotShopClothesTipsView,
         "RobotShopPetSkinTipsView":RobotShopPetSkinTipsView,
         "RobotShopPetTipsView":RobotShopPetTipsView,
         "TipsView":TipsView,
         "TipsViewBig":TipsViewBig,
         "PetIconTips":PetIconTips,
         "BattleLoadingStyleTips":BattleLoadingStyleTips,
         "BattleCardFaceTips":BattleCardFaceTips,
         "BattleBackgroundTips":BattleBackgroundTips,
         "InteractiveBattleEntryTips":InteractiveBattleTextTips
      };
      
      public function CustomTipsFactory()
      {
         super();
      }
      
      public static function get instance() : CustomTipsFactory
      {
         if(_inst == null)
         {
            _inst = new CustomTipsFactory();
         }
         return _inst;
      }
      
      public function getTipsClsByKey(param1:String) : Class
      {
         if(StringUtil.isNullOrEmpty(param1))
         {
            return null;
         }
         if(this.ObjTipsClsMap.hasOwnProperty(param1))
         {
            return this.ObjTipsClsMap[param1];
         }
         return null;
      }
   }
}

