// LATER: decompiled from the live interact/interacthelper (the 2014 copy is lost), written by tools/gen_module.py.
package mmo.interacthelper.petupdate
{
   import flash.display.MovieClip;
   import mmo.interfaces.interacthelper.update.PetUpateTypes;
   
   public class PetUpdateFactory
   {
      
      public function PetUpdateFactory()
      {
         super();
      }
      
      public static function getPetUpdatePacker(param1:MovieClip, param2:String) : PetUpdatePacker
      {
         var _loc3_:PetUpdatePacker = null;
         switch(param2)
         {
            case PetUpateTypes.Type_Learn:
               _loc3_ = new PetUpdatePackerLearn(param1);
               break;
            case PetUpateTypes.Type_Genius:
               _loc3_ = new PetUpdatePackerGenius(param1);
               break;
            case PetUpateTypes.Type_StarGod:
               _loc3_ = new PetUpdatePackerStarGod(param1);
               break;
            default:
               _loc3_ = new PetUpdatePacker(param1);
         }
         return _loc3_;
      }
   }
}

