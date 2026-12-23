// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.cache
{
   import flash.events.Event;
   
   public class ClothesLoaderEvent extends Event
   {
      
      public static const onLoadedCloth:String = "onLoadedCloth";
      
      public var clothBitmap:ClothBitmap;
      
      public function ClothesLoaderEvent(param1:String, param2:ClothBitmap, param3:Boolean = false, param4:Boolean = false)
      {
         super(param1,param3,param4);
         this.clothBitmap = param2;
      }
   }
}

