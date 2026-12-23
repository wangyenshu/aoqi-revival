// LATER: decompiled from the live material_avatarservice.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.avatar.icon
{
   import flash.display.Sprite;
   
   public class IconData
   {
      
      internal var width:int;
      
      internal var height:int;
      
      internal var container:Sprite;
      
      internal var callback:Function;
      
      internal var clothesId:int;
      
      public function IconData(param1:int, param2:int, param3:int, param4:Function)
      {
         super();
         this.clothesId = param1;
         this.container = new Sprite();
         this.width = param2;
         this.height = param3;
         this.callback = param4;
      }
   }
}

