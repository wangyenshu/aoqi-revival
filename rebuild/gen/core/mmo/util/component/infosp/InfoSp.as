// LATER: decompiled from the live library_util.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.util.component.infosp
{
   import flash.display.Sprite;
   import flash.text.TextField;
   
   public class InfoSp
   {
      
      private var panel:Sprite;
      
      private var txtList:Array;
      
      public function InfoSp(param1:Sprite)
      {
         super();
         this.panel = param1;
         this.initComponent();
      }
      
      private function initComponent() : void
      {
         var _loc2_:TextField = null;
         this.txtList = [];
         var _loc1_:int = this.panel.numChildren - 1;
         while(_loc1_ >= 0)
         {
            _loc2_ = this.panel.getChildAt(_loc1_) as TextField;
            if(_loc2_ != null && _loc2_.name.substr(0,5) == "info_")
            {
               this.txtList.push(_loc2_);
            }
            _loc1_--;
         }
      }
      
      public function show(param1:Object) : void
      {
         var _loc2_:TextField = null;
         this.panel.visible = true;
         for each(_loc2_ in this.txtList)
         {
            _loc2_.text = param1[_loc2_.name];
         }
      }
      
      public function dismiss(param1:Boolean = false) : void
      {
         var _loc2_:TextField = null;
         this.panel.visible = param1;
         for each(_loc2_ in this.txtList)
         {
            _loc2_.text = "";
         }
      }
   }
}

