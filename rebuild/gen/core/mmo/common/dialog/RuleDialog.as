// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.dialog
{
   import com.fairygui.GComponent;
   import com.fairygui.GRichTextField;
   import flash.utils.getDefinitionByName;
   import mmo.common.aoqi.core.AQGPanel;
   
   public class RuleDialog extends AQGPanel
   {
      
      private static var Config:Object;
      
      private static const URL:String = "config/rule/ruleconfig.json";
      
      private var _data:Array;
      
      private var ruleId:*;
      
      public function RuleDialog(param1:*)
      {
         var _loc2_:Class = null;
         var _loc3_:* = undefined;
         super("common/dialog.fui","RuleDialog");
         this.ruleId = param1;
         if(!RuleDialog.Config)
         {
            _loc2_ = getDefinitionByName("mmo.config.RuleConfig") as Class;
            _loc3_ = _loc2_["Config"];
            RuleDialog.Config = _loc3_;
         }
      }
      
      override protected function initComponents() : void
      {
         var _loc3_:* = undefined;
         super.initComponents();
         var _loc1_:Array = [];
         if(this.ruleId instanceof Array)
         {
            _loc1_ = this.ruleId;
         }
         else
         {
            _loc3_ = RuleDialog.Config[this.ruleId];
            if(!(_loc3_ instanceof Array))
            {
               _loc3_ = [_loc3_];
            }
            _loc1_ = _loc3_ || [];
         }
         this._data = _loc1_;
         var _loc2_:* = getChildEx("list").asList;
         _loc2_.itemRenderer = this.renderItem;
         _loc2_.numItems = this._data.length;
      }
      
      override public function dispose() : void
      {
         super.dispose();
         this._data = null;
         this.ruleId = null;
      }
      
      private function renderItem(param1:Number, param2:GComponent) : void
      {
         var _loc3_:* = this._data[param1];
         setText([param2,"txtTitle"],_loc3_["t"]);
         var _loc4_:* = getChildEx([param2,"txtContent"]) as GRichTextField;
         _loc4_.text = _loc3_["c"];
      }
   }
}

