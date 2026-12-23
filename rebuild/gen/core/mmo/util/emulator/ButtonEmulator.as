// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.emulator
{
   import com.fairygui.GButton;
   import flash.display.SimpleButton;
   import flash.utils.getQualifiedClassName;
   
   public class ButtonEmulator extends InteractiveObjectEmulator
   {
      
      public function ButtonEmulator(param1:*)
      {
         super(param1);
         if(param1 is SimpleButton || param1 is GButton)
         {
            return;
         }
         throw new Error("nonsupport type " + getQualifiedClassName(param1) + " only support SimpleButton and GButton");
      }
      
      public function get asSimpleButton() : SimpleButton
      {
         return this._source as SimpleButton;
      }
      
      public function get enabled() : Boolean
      {
         return this._source.enabled;
      }
      
      public function set enabled(param1:Boolean) : void
      {
         this._source.enabled = param1;
      }
   }
}

