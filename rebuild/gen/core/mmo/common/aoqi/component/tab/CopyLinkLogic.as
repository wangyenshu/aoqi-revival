// LATER: decompiled from the live library_common.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.common.aoqi.component.tab
{
   import flash.display.DisplayObject;
   import flash.events.MouseEvent;
   import flash.events.TextEvent;
   import flash.geom.Point;
   import flash.system.System;
   import flash.utils.getQualifiedClassName;
   import mmo.common.EventBinder;
   import mmo.common.dialog.NewDialog;
   
   internal class CopyLinkLogic
   {
      
      public static const EVENT_KEY:String = "COPY_LINK";
      
      public static const HYPER_LINK_TEXT:String = "<a href=\"event:" + EVENT_KEY + "\"><u>点击生成链接 (DEBUG)</u></a>";
      
      public function CopyLinkLogic()
      {
         super();
      }
      
      public static function handle(param1:*, param2:*, param3:Point, param4:String, param5:DisplayObject, param6:Function, param7:Function, param8:Function) : void
      {
         var ctrlState:Object = null;
         var rText:* = param1;
         var panelRef:* = param2;
         var panelScale:Point = param3;
         var panelOpeningParam:String = param4;
         var targetForMouseEvent:DisplayObject = param5;
         var funcGetSelectedTabId:Function = param6;
         var funcCheckRTextDown:Function = param7;
         var funcCreatePanelOpeningPrefix:Function = param8;
         ctrlState = {
            "down":false,
            "downX":NaN,
            "downY":NaN,
            "rX":NaN,
            "rY":NaN
         };
         new EventBinder(targetForMouseEvent).bind(rText,TextEvent.LINK,function(param1:TextEvent):*
         {
            var jumpStr:* = undefined;
            var actName:* = undefined;
            var evt:TextEvent = param1;
            if(Point.distance(new Point(ctrlState["rX"],ctrlState["rY"]),new Point(rText.x,rText.y)) > 3)
            {
               return;
            }
            if(evt.text == EVENT_KEY)
            {
               ctrlState["down"] = false;
               if(funcCreatePanelOpeningPrefix != null)
               {
                  jumpStr = funcCreatePanelOpeningPrefix() + "_" + funcGetSelectedTabId();
               }
               else
               {
                  actName = getQualifiedClassName(panelRef).replace("::",",").split(".")[3];
                  jumpStr = "btnNewAct_" + actName + "_" + panelOpeningParam + "_" + funcGetSelectedTabId();
               }
               try
               {
                  System.setClipboard(jumpStr);
                  NewDialog.showSucceedMessage("已复制到粘贴板\n" + jumpStr);
               }
               catch(e:Error)
               {
                  NewDialog.showFailMessage("无法访问粘贴板");
               }
            }
         }).bind(targetForMouseEvent,MouseEvent.MOUSE_UP,function(param1:MouseEvent):*
         {
            ctrlState["down"] = false;
         }).bind(targetForMouseEvent,MouseEvent.MOUSE_DOWN,function(param1:MouseEvent):*
         {
            if(Boolean(funcCheckRTextDown(param1)))
            {
               ctrlState["down"] = true;
               ctrlState["downX"] = param1.stageX;
               ctrlState["downY"] = param1.stageY;
               ctrlState["rX"] = rText.x;
               ctrlState["rY"] = rText.y;
            }
         }).bind(targetForMouseEvent,MouseEvent.MOUSE_MOVE,function(param1:MouseEvent):*
         {
            if(!ctrlState["down"])
            {
               return;
            }
            rText.x = ctrlState["rX"] + (param1.stageX - ctrlState["downX"]) * panelScale.x;
            rText.y = ctrlState["rY"] + (param1.stageY - ctrlState["downY"]) * panelScale.y;
         });
      }
   }
}

