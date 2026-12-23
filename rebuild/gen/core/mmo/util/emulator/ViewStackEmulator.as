// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GObject;
   
   public class ViewStackEmulator extends SpriteEmulator
   {
      
      public function ViewStackEmulator(param1:GObject = null)
      {
         super(param1);
      }
      
      public function get selectedIndex() : int
      {
         return this._controller.selectedIndex;
      }
      
      public function set selectedIndex(param1:int) : void
      {
         this._controller.selectedIndex = param1;
      }
      
      public function get selection() : GObject
      {
         return this.source.asCom.getChild("item" + this._controller.selectedIndex);
      }
   }
}

