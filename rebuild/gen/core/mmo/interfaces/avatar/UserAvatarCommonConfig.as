// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar
{
   import mmo.loader.common.datastructures.HashMap;
   
   public class UserAvatarCommonConfig
   {
      
      public static const ClothesNeedCheckCount:Object = {
         "5":2,
         "7":3,
         "3211":3,
         "3212":3,
         "3214":2
      };
      
      public static const replaceMapForClassic:HashMap = new HashMap();
      
      public static const replaceMapForPopular:HashMap = new HashMap();
      
      public static const CannotTakeOffArr:Array = [[SkinPosInfo.DI_SE__SHOU_BI_QIAN,SkinPosInfo.DI_SE__QU_GAN,SkinPosInfo.DI_SE__SHOU_BI_HOU],[SkinPosInfo.DI_SE__QU_GAN,SkinPosInfo.DI_SE__XIA,SkinPosInfo.ZUO_SHOU_SHOU_XING,SkinPosInfo.YOU_SHOU_SHOU_XING]];
      
      public static const hidePartsMap:HashMap = new HashMap();
      
      public static const CommonNewUserClothesArr:Array = [[6,7],[3218,3219,3220,3221,3222]];
      
      replaceMapForClassic.add(SkinPosInfo.YI_FU__QU_GAN,5);
      replaceMapForClassic.add(SkinPosInfo.DI_SE__TOU_BU,6);
      replaceMapForClassic.add(SkinPosInfo.DI_SE__SHOU_BI_QIAN,7);
      replaceMapForClassic.add(SkinPosInfo.DI_SE__QU_GAN,7);
      replaceMapForClassic.add(SkinPosInfo.DI_SE__SHOU_BI_HOU,7);
      replaceMapForPopular.add(SkinPosInfo.YI_FU__XIU_ZI_QIAN,3211);
      replaceMapForPopular.add(SkinPosInfo.YI_FU__XIU_ZI_HOU,3211);
      replaceMapForPopular.add(SkinPosInfo.YI_FU__SHANG_YI,3211);
      replaceMapForPopular.add(SkinPosInfo.YI_FU__QU_GAN,3212);
      replaceMapForPopular.add(SkinPosInfo.QUN_BAI,3212);
      replaceMapForPopular.add(SkinPosInfo.QUN_BAI_HOU,3212);
      replaceMapForPopular.add(SkinPosInfo.DI_SE__TOU_BU,3213);
      replaceMapForPopular.add(SkinPosInfo.DI_SE__QU_GAN,3214);
      replaceMapForPopular.add(SkinPosInfo.DI_SE__XIA,3214);
      replaceMapForPopular.add(SkinPosInfo.ZUO_SHOU_SHOU_XING,3215);
      replaceMapForPopular.add(SkinPosInfo.YOU_SHOU_SHOU_XING,3216);
      hidePartsMap.add(0,SkinPosInfo.DI_SE__QU_GAN);
      hidePartsMap.add(1,SkinPosInfo.DI_SE__XIA);
      hidePartsMap.add(2,SkinPosInfo.ZUO_SHOU_SHOU_XING);
      hidePartsMap.add(3,SkinPosInfo.YOU_SHOU_SHOU_XING);
      
      public function UserAvatarCommonConfig()
      {
         super();
      }
   }
}

