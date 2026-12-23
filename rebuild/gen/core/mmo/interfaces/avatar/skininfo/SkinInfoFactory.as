// LATER: decompiled from the live library_interfaces.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.interfaces.avatar.skininfo
{
   import mmo.interfaces.avatar.SkinInfo;
   import mmo.interfaces.avatar.ridepet.RidePetSkinInfo;
   
   public class SkinInfoFactory
   {
      
      public static const CLOTHES:SkinInfo = new SkinInfo();
      
      public static const CLOTHES_STAND_MOVIE:SkinInfo = new SkinInfoForStandMoviePlayer();
      
      public static const SCENE_PET_STAND_MOVIE:SkinInfo = new SkinInfoForStandMoviePet();
      
      public static const NEW_RIDE_PET:RidePetSkinInfo = new RidePetSkinInfo();
      
      public function SkinInfoFactory()
      {
         super();
      }
   }
}

