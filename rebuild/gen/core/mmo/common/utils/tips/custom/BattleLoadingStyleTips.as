// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.custom
{
   import flash.display.DisplayObject;
   import flash.display.DisplayObjectContainer;
   import flash.display.Sprite;
   import flash.system.ApplicationDomain;
   import flash.text.TextField;
   import mmo.common.DisplayUtil;
   import mmo.common.helper.ActUtil;
   import mmo.interfaces.tips.ITips;
   import mmo.loader.scheduler.ResScheduler;
   
   public class BattleLoadingStyleTips extends Sprite implements ITips
   {
      
      private static const URL_PRE:String = "battleloadingstyle/style_";
      
      private static const CLS_PRE:String = "mmo.battleloadingstyle.LoadingStyle_";
      
      private var _res:Sprite;
      
      public function BattleLoadingStyleTips()
      {
         super();
      }
      
      public function callBack(param1:Object, param2:Sprite = null) : void
      {
         var id:String;
         var sp:Sprite = null;
         var params:Object = param1;
         var res:Sprite = param2;
         this._res = res;
         this.addChild(this._res);
         id = params["styleId"];
         DisplayUtil.clearContainer(this._res["spStyle"]);
         sp = new Sprite();
         this._res["spStyle"].addChild(sp);
         ResScheduler.getTempResource(URL_PRE + id,function(param1:Sprite, param2:ApplicationDomain):void
         {
            if(sp != null)
            {
               removeText(param1);
               ActUtil.setVisible(param1["mcprogress"],false);
               sp.addChild(param1);
            }
         },CLS_PRE + id);
      }
      
      private function removeText(param1:DisplayObject) : void
      {
         var _loc2_:int = 0;
         if(param1 is TextField)
         {
            if(param1.name != "")
            {
               ActUtil.setText(param1 as TextField,"");
            }
         }
         else if(param1 is DisplayObjectContainer)
         {
            _loc2_ = 0;
            while(_loc2_ < (param1 as DisplayObjectContainer).numChildren)
            {
               this.removeText((param1 as DisplayObjectContainer).getChildAt(_loc2_));
               _loc2_++;
            }
         }
      }
   }
}

