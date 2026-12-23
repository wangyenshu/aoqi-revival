// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.utils.tips.commands
{
   import flash.display.DisplayObject;
   import flash.display.Sprite;
   import mmo.common.loader.LoadResUtil;
   import mmo.common.utils.tips.TipsInfoLoadFile;
   import mmo.common.utils.tips.custom.CustomTipsFactory;
   import mmo.interfaces.tips.ITips;
   import mmo.loader.scheduler.ResScheduler;
   import mmo.util.command.ISceneCommand;
   import mmo.util.command.SceneSimpleCommand;
   
   public class LoadFileTipsCommand extends SceneSimpleCommand implements ISceneCommand
   {
      
      private var _content:Object;
      
      private var _isCancel:Boolean;
      
      public function LoadFileTipsCommand()
      {
         super();
         this._isCancel = false;
      }
      
      override public function execute(param1:Object) : void
      {
         this._content = param1;
         var _loc2_:TipsInfoLoadFile = param1["info"] as TipsInfoLoadFile;
         LoadResUtil.getResInDomian(_loc2_.fileName,_loc2_.className,this.onGetTips,_loc2_.domain);
      }
      
      override public function cancel() : void
      {
         this._isCancel = true;
         var _loc1_:TipsInfoLoadFile = this._content["info"] as TipsInfoLoadFile;
         ResScheduler.cancel(_loc1_.fileName,this.onGetTips);
         this._content = null;
         super.cancel();
      }
      
      private function onGetTips(param1:DisplayObject) : void
      {
         this.setTips(param1);
      }
      
      private function setTips(param1:DisplayObject) : void
      {
         var _loc4_:ITips = null;
         if(this._isCancel)
         {
            return;
         }
         var _loc2_:TipsInfoLoadFile = this._content["info"] as TipsInfoLoadFile;
         var _loc3_:Class = CustomTipsFactory.instance.getTipsClsByKey(_loc2_.customClassTipsKey);
         if(_loc3_ == null)
         {
            this._content["tips"] = param1;
            (param1 as Sprite).mouseEnabled = false;
            (param1 as Sprite).mouseChildren = false;
            if(param1 is ITips)
            {
               ITips(param1).callBack((_loc2_ as TipsInfoLoadFile).params);
            }
         }
         else
         {
            _loc4_ = new _loc3_() as ITips;
            this._content["tips"] = _loc4_;
            (param1 as Sprite).mouseEnabled = false;
            (param1 as Sprite).mouseChildren = false;
            _loc4_.callBack(_loc2_.params,param1 as Sprite);
         }
         succeed(this._content);
         this._content = null;
      }
   }
}

