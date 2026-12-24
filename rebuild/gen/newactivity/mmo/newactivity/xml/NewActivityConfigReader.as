// LATER: decompiled from the live newactivity/newactivityservice.swf (the 2014 copy is lost), written by tools/gen_module.py.
// REVIVAL: patched (tools/data/module-patches.json): the activities of later years came in configuration files of their own (config/configinemergency, configselfblock) the 2014 client does not load: none; the live BootLoader's row check is ConfigCompat's (play.swf is not on a module's build path). The 2014 activities are those of the 2014 configuration (mmo.config.DocClass newactivityconfig, newactivitysceneobjectconfig); ConfigReader.isTesting is later (the live test switch): off (an activity could not be opened from its thing in the scene).
package mmo.newactivity.xml
{
   import flash.utils.getDefinitionByName;
   import mmo.revival.ConfigCompat;
   import mmo.ServerClient;
   import mmo.common.DateUtil;
   import mmo.common.dialog.NewDialog;
   import mmo.common.helper.ActUtil;
   import mmo.config.ConfigReader;
   import mmo.interfaces.newactivity.NewActivityConfigInfo;
   import mmo.newactivity.data.NewActivitySceneObjectInfo;
   import mmo.newactivity.data.NewActivityType;
   
   public class NewActivityConfigReader
   {
      
      private static var _instance:NewActivityConfigReader;
      
      private static const MULTI_LOGIC_NOT_EFFECTIVE:String = "not_effective";
      
      private static const MULTI_LOGIC_EFFECTIVE:String = "effective";
      
      private static const MULTI_LOGIC_DENIED:String = "denied";
      
      private static const DEBUG_TRACE_ENABLED:Boolean = false;
      
      private var _allActivityMap:Object;
      
      private var _duplicatedMap:Object = null;
      
      private var _duplicatedError:Error = null;
      
      private var _normalActivityList:Array;
      
      private var _sceneActivityMap:Object;
      
      private var _allSceneActivtyList:Array;
      
      private var _allBlockedActivityMap:Object;
      
      private var _version2ActivityListMap:Object;
      
      private var _referencesMap:Object;
      
      private var _allSceneObjectMapBySceneName:Object;
      
      private var _allSceneObjectMapByName:Object;
      
      private var _sceneObjList:Array = ["newactivitysceneobjectconfig"];
      
      private var _activityList:Array = ["newactivityconfig"];
      
      private var _onlineState:Object = {};
      
      private var _currentVersionCache:String = null;
      
      public function NewActivityConfigReader()
      {
         super();
         this._allActivityMap = {};
         this._version2ActivityListMap = {};
         this._referencesMap = {};
         this.parseSceneObjectConfig();
         this.parseNewActConfig();
         this.parseEmergency();
         this.parseSelfBlock();
      }
      
      public static function get instance() : NewActivityConfigReader
      {
         if(_instance == null)
         {
            _instance = new NewActivityConfigReader();
         }
         return _instance;
      }
      
      public function getXml(param1:String) : XML
      {
         var _loc2_:Class = getDefinitionByName("mmo.config.DocClass") as Class;
         return new XML(_loc2_[param1]);
      }
      
      public function getFutureXml(param1:String) : XML
      {
         var _loc2_:Class = null;
         var _loc3_:XML = null;
         try
         {
            _loc2_ = getDefinitionByName("mmo.configfuture.DocClass") as Class;
            return new XML(_loc2_[param1]);
         }
         catch(e:Error)
         {
         }
         return null;
      }
      
      public function getEmergencyXml(param1:String) : XML
      {
         var _loc2_:Class = null;
         try
         {
            _loc2_ = getDefinitionByName("mmo.configinemergency.DocClass") as Class;
            return new XML(_loc2_[param1]);
         }
         catch(e:Error)
         {
         }
         return new XML("<config/>");
      }
      
      private function parseEmergency() : void
      {
         var _loc1_:String = null;
         var _loc2_:XML = null;
         var _loc3_:XMLList = null;
         var _loc4_:XML = null;
         var _loc5_:String = null;
         var _loc6_:XML = null;
         for each(_loc1_ in this._sceneObjList)
         {
            _loc2_ = this.getEmergencyXml(_loc1_);
            _loc3_ = _loc2_.scene;
            for each(_loc4_ in _loc3_)
            {
               _loc5_ = _loc4_.@name;
               this._allSceneObjectMapBySceneName[_loc5_] = this.buildSceneObjectList(_loc4_.s,_loc5_);
            }
         }
         for each(_loc1_ in this._activityList)
         {
            _loc6_ = this.getEmergencyXml(_loc1_);
            if(_loc6_.activity.a != undefined)
            {
               this.parseActivityConfig(_loc6_.activity.a);
            }
            if(_loc6_.sceneactivity.scene != undefined)
            {
               this.parseSceneActivtyConfig(_loc6_.sceneactivity.scene);
            }
            if(_loc6_.allscene.a != undefined)
            {
               this.parseAllSceneActivityConfig(_loc6_.allscene.a);
            }
         }
      }
      
      private function parseSelfBlock() : void
      {
         this._allBlockedActivityMap = {};
         try
         {
            var _loc1_:Class = getDefinitionByName("mmo.configselfblock.DocClass") as Class;
            this._allBlockedActivityMap = _loc1_["selfBlockActJsonObj"] || {};
         }
         catch(e:Error)
         {
         }
      }
      
      private function parseSceneObjectConfig() : void
      {
         var _loc1_:String = null;
         var _loc2_:XML = null;
         var _loc3_:XMLList = null;
         var _loc4_:XML = null;
         var _loc5_:String = null;
         this._allSceneObjectMapBySceneName = {};
         this._allSceneObjectMapByName = {};
         for each(_loc1_ in this._sceneObjList)
         {
            _loc2_ = this.getXml(_loc1_);
            _loc3_ = _loc2_.scene;
            for each(_loc4_ in _loc3_)
            {
               _loc5_ = _loc4_.@name;
               this._allSceneObjectMapBySceneName[_loc5_] = this.buildSceneObjectList(_loc4_.s,_loc5_);
            }
         }
      }
      
      private function buildSceneObjectList(param1:XMLList, param2:String) : Array
      {
         var _loc3_:XML = null;
         var _loc4_:Array = null;
         var _loc5_:NewActivitySceneObjectInfo = null;
         var _loc6_:* = 0;
         var _loc7_:String = null;
         if(this._allSceneObjectMapBySceneName[param2] != null)
         {
            _loc4_ = this._allSceneObjectMapBySceneName[param2];
         }
         else
         {
            _loc4_ = [];
         }
         for each(_loc3_ in param1)
         {
            if(!(_loc3_.@name == undefined || _loc3_.@name == ""))
            {
               _loc6_ = int(_loc4_.length - 1);
               while(_loc6_ >= 0)
               {
                  _loc5_ = _loc4_[_loc6_];
                  if(_loc5_.name == _loc3_.@name)
                  {
                     _loc4_.splice(_loc6_,1);
                     break;
                  }
                  _loc6_--;
               }
               _loc7_ = this.checkXmlWithMultiLogic(_loc3_);
               if(_loc7_ == MULTI_LOGIC_NOT_EFFECTIVE)
               {
                  if(!ConfigCompat.checkXmlIsShow(_loc3_))
                  {
                     continue;
                  }
                  if(!this.checkXmlIsOnline(_loc3_))
                  {
                     this.deleteByKey(_loc3_.@name,this._allSceneObjectMapByName);
                     continue;
                  }
               }
               else if(_loc7_ == MULTI_LOGIC_DENIED)
               {
                  continue;
               }
               _loc5_ = new NewActivitySceneObjectInfo(_loc3_,param2);
               _loc4_.push(_loc5_);
               this._allSceneObjectMapByName[_loc5_.name] = _loc5_;
            }
         }
         return _loc4_;
      }
      
      private function parseNewActConfig() : void
      {
         var _loc1_:String = null;
         var _loc2_:XML = null;
         var _loc3_:Array = null;
         var _loc4_:* = undefined;
         this._duplicatedMap = null;
         for each(_loc1_ in this._activityList)
         {
            this.parseNewActConfigByAllXML(this.getXml(_loc1_));
            _loc2_ = this.getFutureXml(_loc1_);
            if(_loc2_ != null)
            {
               this.parseNewActConfigByAllXML(_loc2_);
            }
         }
         if(this._duplicatedMap != null)
         {
            _loc3_ = [];
            for(_loc4_ in this._duplicatedMap)
            {
               _loc3_.push(_loc4_);
            }
            this._duplicatedError = new Error("Duplicated keys: " + _loc3_.join(", "));
         }
      }
      
      private function parseNewActConfigByAllXML(param1:XML) : void
      {
         this.parseActivityConfig(param1.activity.a);
         this.parseSceneActivtyConfig(param1.sceneactivity.scene);
         this.parseAllSceneActivityConfig(param1.allscene.a);
         this.parseWeeks(param1.week);
         this.parseReferences(param1.references.r);
      }
      
      private function parseWeeks(param1:XMLList) : void
      {
         var week:XML = null;
         var activityXmlList:XMLList = null;
         var weekXmlList:XMLList = param1;
         this.debugTrace(function():*
         {
            return "weekXmlList:" + weekXmlList.toXMLString();
         });
         for each(week in weekXmlList)
         {
            activityXmlList = week.a;
            this.parseWeekActivity(week,activityXmlList);
         }
      }
      
      private function parseReferences(param1:XMLList) : void
      {
         var _loc2_:int = 0;
         while(_loc2_ < param1.length())
         {
            this._referencesMap[param1[_loc2_].@name] = param1[_loc2_].@scan.toString().split(",");
            _loc2_++;
         }
      }
      
      private function parseWeekActivity(param1:XML, param2:XMLList) : void
      {
         var activity:XML = null;
         var normalActivityXmlStr:String = null;
         var normalActivityXmlList:XMLList = null;
         var sceneActivityXmlStr:String = null;
         var sceneActivityXmlList:XMLList = null;
         var allSceneActivityXmlStr:String = null;
         var allSceneActivityXmlList:XMLList = null;
         var week:XML = param1;
         var activityXmlList:XMLList = param2;
         activityXmlList = this.setDefalutActs(week,activityXmlList);
         var normalActivityXml:Array = [];
         var sceneActivityXml:Array = [];
         var allSceneActivityXml:Array = [];
         for each(activity in activityXmlList)
         {
            if(activity.@type == NewActivityType.Normal_Activity)
            {
               normalActivityXml.push(activity.toXMLString());
            }
            else if(activity.@type == NewActivityType.Scene_Activity)
            {
               sceneActivityXml.push(activity.toXMLString());
            }
            else if(activity.@type == NewActivityType.World_Activity)
            {
               allSceneActivityXml.push(activity.toXMLString());
            }
         }
         normalActivityXmlStr = normalActivityXml.join("");
         this.debugTrace(function():*
         {
            return "tempXmlStr:" + normalActivityXmlStr;
         });
         normalActivityXmlList = new XMLList(normalActivityXmlStr);
         this.debugTrace(function():*
         {
            return "week normalActivityXmlList:" + normalActivityXmlList.toXMLString();
         });
         sceneActivityXmlStr = sceneActivityXml.join("");
         this.debugTrace(function():*
         {
            return "tempXmlStr:" + sceneActivityXmlStr;
         });
         sceneActivityXmlList = new XMLList(sceneActivityXmlStr);
         sceneActivityXmlList = this.handleSceneActivityInWeekSpeciallay(sceneActivityXmlList);
         this.debugTrace(function():*
         {
            return "week sceneActivityXmlList:" + sceneActivityXmlList.toXMLString();
         });
         allSceneActivityXmlStr = allSceneActivityXml.join("");
         this.debugTrace(function():*
         {
            return "tempXmlStr:" + allSceneActivityXmlStr;
         });
         allSceneActivityXmlList = new XMLList(allSceneActivityXmlStr);
         this.debugTrace(function():*
         {
            return "week allSceneActivityXmlList:" + allSceneActivityXmlList.toXMLString();
         });
         this.parseActivityConfig(normalActivityXmlList);
         this.parseSceneActivtyConfig(sceneActivityXmlList);
         this.parseAllSceneActivityConfig(allSceneActivityXmlList);
      }
      
      private function handleSceneActivityInWeekSpeciallay(param1:XMLList) : XMLList
      {
         var sceneName2Arr:Object = null;
         var activity:XML = null;
         var resultSceneActivityXmlList:XMLList = null;
         var resultSceneActivityXmlStr:* = undefined;
         var headUnitSceneTag:String = null;
         var tailUnitSceneTag:String = null;
         var tempSceneName:* = undefined;
         var sceneNames:String = null;
         var sceneNameArray:Array = null;
         var tmpArr:Array = null;
         var sceneActivityXmlList:XMLList = param1;
         sceneName2Arr = {};
         for each(activity in sceneActivityXmlList)
         {
            sceneNames = activity.@sceneName;
            sceneNameArray = sceneNames.split(",");
            sceneNameArray.forEach(function(param1:String, param2:int, param3:*):*
            {
               if(sceneName2Arr[param1] == null)
               {
                  sceneName2Arr[param1] = [];
               }
               sceneName2Arr[param1].push(activity.toXMLString());
            });
         }
         resultSceneActivityXmlStr = "";
         headUnitSceneTag = "<scene name=\"#sceneName#\">";
         tailUnitSceneTag = "</scene>";
         for(tempSceneName in sceneName2Arr)
         {
            tmpArr = sceneName2Arr[tempSceneName];
            resultSceneActivityXmlStr += headUnitSceneTag;
            resultSceneActivityXmlStr = resultSceneActivityXmlStr.replace(/#sceneName#/g,tempSceneName);
            resultSceneActivityXmlStr += tmpArr.join("");
            resultSceneActivityXmlStr += tailUnitSceneTag;
         }
         this.debugTrace("resultSceneActivityXmlStr:" + resultSceneActivityXmlStr);
         resultSceneActivityXmlList = new XMLList(resultSceneActivityXmlStr);
         return resultSceneActivityXmlList;
      }
      
      private function setDefalutActs(param1:XML, param2:XMLList) : XMLList
      {
         var _loc6_:XML = null;
         var _loc7_:XMLList = null;
         var _loc3_:String = "";
         var _loc4_:int = 0;
         var _loc5_:String = param1.@version;
         for each(_loc6_ in param2)
         {
            if(_loc6_.@type == undefined || _loc6_.@type == "")
            {
               _loc3_ += this.insertAttributeWhenNotExsited({
                  "version":_loc5_,
                  "startTime":_loc5_,
                  "type":NewActivityType.Normal_Activity,
                  "index":_loc4_
               },_loc6_);
            }
            else
            {
               _loc3_ += this.insertAttributeWhenNotExsited({
                  "version":_loc5_,
                  "startTime":_loc5_,
                  "index":_loc4_
               },_loc6_);
            }
            _loc4_++;
         }
         return new XMLList(_loc3_);
      }
      
      private function insertAttributeWhenNotExsited(param1:Object, param2:XML) : String
      {
         var _loc5_:String = null;
         var _loc6_:String = null;
         var _loc7_:int = 0;
         var _loc8_:String = null;
         var _loc3_:String = param2.toXMLString();
         this.debugTrace("insertAttributeWhenNotExsited actvityXmlStr:" + _loc3_);
         var _loc4_:String = param1["version"];
         for(_loc5_ in param1)
         {
            _loc6_ = param1[_loc5_];
            if(param2.attribute(_loc5_) == undefined || param2.attribute(_loc5_) == "")
            {
               _loc7_ = _loc3_.indexOf("/>");
               _loc3_ = _loc3_.substring(0,_loc7_) + " " + _loc5_ + "=\"" + _loc6_ + "\" " + _loc3_.substring(_loc7_);
            }
            else if(_loc5_ == "startTime")
            {
               _loc8_ = param2.attribute(_loc5_);
               if(_loc8_.indexOf(":") == -1 && DateUtil.parseDate(_loc8_).getTime() > DateUtil.parseDate(_loc4_).getTime())
               {
                  _loc3_ = _loc3_.replace(_loc8_,_loc8_ + " 2:0:0");
               }
            }
         }
         return _loc3_;
      }
      
      private function parseActivityConfig(param1:XMLList) : void
      {
         var _loc3_:NewActivityConfigInfo = null;
         var _loc4_:Boolean = false;
         var _loc5_:* = 0;
         var _loc6_:NewActivityConfigInfo = null;
         if(null == this._normalActivityList)
         {
            this._normalActivityList = new Array();
         }
         var _loc2_:Array = this.buildActivityList(param1,NewActivityType.Normal_Activity,"");
         for each(_loc3_ in _loc2_)
         {
            _loc4_ = false;
            _loc5_ = int(this._normalActivityList.length - 1);
            while(_loc5_ >= 0)
            {
               _loc6_ = this._normalActivityList[_loc5_];
               if(this._allActivityMap.hasOwnProperty(_loc6_.activityName) && null == this._allActivityMap[_loc6_.activityName])
               {
                  this._normalActivityList.splice(_loc5_,1);
               }
               else if(_loc3_.activityName == _loc6_.activityName)
               {
                  this._normalActivityList[_loc5_] = _loc3_;
                  _loc4_ = true;
                  break;
               }
               _loc5_--;
            }
            if(!_loc4_)
            {
               this._normalActivityList.push(_loc3_);
            }
         }
      }
      
      private function parseSceneActivtyConfig(param1:XMLList) : void
      {
         var _loc2_:XML = null;
         var _loc3_:String = null;
         var _loc4_:Array = null;
         var _loc5_:Array = null;
         var _loc6_:NewActivityConfigInfo = null;
         var _loc7_:Boolean = false;
         var _loc8_:* = 0;
         var _loc9_:NewActivityConfigInfo = null;
         if(null == this._sceneActivityMap)
         {
            this._sceneActivityMap = {};
         }
         for each(_loc2_ in param1)
         {
            _loc3_ = _loc2_.@name;
            _loc4_ = this.buildActivityList(_loc2_.a,NewActivityType.Scene_Activity,_loc3_);
            _loc5_ = this._sceneActivityMap[_loc3_];
            if(null == _loc5_)
            {
               this._sceneActivityMap[_loc3_] = _loc4_;
            }
            else
            {
               for each(_loc6_ in _loc4_)
               {
                  _loc7_ = false;
                  _loc8_ = int(_loc5_.length - 1);
                  while(_loc8_ >= 0)
                  {
                     _loc9_ = _loc5_[_loc8_];
                     if(this._allActivityMap.hasOwnProperty(_loc9_.activityName) && null == this._allActivityMap[_loc9_.activityName])
                     {
                        _loc5_.splice(_loc8_,1);
                     }
                     else if(_loc6_.activityName == _loc9_.activityName)
                     {
                        _loc5_[_loc8_] = _loc6_;
                        _loc7_ = true;
                        break;
                     }
                     _loc8_--;
                  }
                  if(!_loc7_)
                  {
                     _loc5_.push(_loc6_);
                  }
               }
            }
         }
      }
      
      private function parseAllSceneActivityConfig(param1:XMLList) : void
      {
         var _loc3_:NewActivityConfigInfo = null;
         var _loc4_:Boolean = false;
         var _loc5_:* = 0;
         var _loc6_:NewActivityConfigInfo = null;
         var _loc2_:Array = this.buildActivityList(param1,NewActivityType.World_Activity,"");
         if(this._allSceneActivtyList != null)
         {
            for each(_loc3_ in _loc2_)
            {
               _loc4_ = false;
               _loc5_ = int(this._allSceneActivtyList.length - 1);
               while(_loc5_ >= 0)
               {
                  _loc6_ = this._allSceneActivtyList[_loc5_];
                  if(this._allActivityMap.hasOwnProperty(_loc6_.activityName) && null == this._allActivityMap[_loc6_.activityName])
                  {
                     this._allSceneActivtyList.splice(_loc5_,1);
                  }
                  else if(_loc3_.activityName == _loc6_.activityName)
                  {
                     this._allSceneActivtyList[_loc5_] = _loc3_;
                     _loc4_ = true;
                     break;
                  }
                  _loc5_--;
               }
               if(!_loc4_)
               {
                  this._allSceneActivtyList.push(_loc3_);
               }
            }
         }
         else
         {
            this._allSceneActivtyList = _loc2_;
         }
      }
      
      private function buildActivityList(param1:XMLList, param2:String, param3:String = "") : Array
      {
         var _loc5_:XML = null;
         var _loc6_:String = null;
         var _loc7_:NewActivityConfigInfo = null;
         var _loc4_:Array = [];
         for each(_loc5_ in param1)
         {
            _loc6_ = this.checkXmlWithMultiLogic(_loc5_);
            if(_loc6_ == MULTI_LOGIC_NOT_EFFECTIVE)
            {
               if(!ConfigCompat.checkXmlIsShow(_loc5_))
               {
                  continue;
               }
               if(!this.checkXmlIsOnline(_loc5_))
               {
                  this.deleteByKey(_loc5_.@name,this._allActivityMap);
                  this.deleteByKey(_loc5_.@name,this._allSceneActivtyList);
                  continue;
               }
            }
            else if(_loc6_ == MULTI_LOGIC_DENIED)
            {
               continue;
            }
            _loc7_ = new NewActivityConfigInfo(_loc5_.@index,param2,_loc5_.@name,_loc5_.@file,_loc5_.@cls,_loc5_.@life,param3,_loc5_.@surveyId,_loc5_.@version,_loc5_.@desc,_loc5_.@link,_loc5_.@copyLink,_loc5_.@cf == "true");
            _loc4_.push(_loc7_);
            if(this._allActivityMap[_loc5_.@name] != null)
            {
               if(param2 != NewActivityType.Scene_Activity)
               {
                  if(this._duplicatedMap == null)
                  {
                     this._duplicatedMap = {};
                  }
                  this._duplicatedMap[_loc5_.@name] = "M";
               }
            }
            this._allActivityMap[_loc5_.@name] = _loc7_;
            this.generateVersion2ActivityListMap(_loc7_);
         }
         return _loc4_;
      }
      
      private function generateVersion2ActivityListMap(param1:NewActivityConfigInfo) : void
      {
         var isOverride:Boolean;
         var tmpArray:Array = null;
         var actInfo:NewActivityConfigInfo = param1;
         var version:String = actInfo.version;
         if(this._version2ActivityListMap[version] == null)
         {
            this.debugTrace("generateVersion2ActivityListMap:" + actInfo.version);
            this._version2ActivityListMap[version] = new Array();
         }
         tmpArray = this._version2ActivityListMap[version];
         isOverride = false;
         tmpArray.forEach(function(param1:NewActivityConfigInfo, param2:int, param3:*):*
         {
            if(param1.activityName == actInfo.activityName)
            {
               tmpArray[param2] = actInfo;
               isOverride = true;
            }
         });
         if(actInfo.version != NewActivityConfigInfo.VersionDefault)
         {
            this.debugTrace("generateVersion2ActivityListMap:" + actInfo.activityName + ":" + actInfo.version + "->" + actInfo.type);
         }
         if(!isOverride)
         {
            this._version2ActivityListMap[version].push(actInfo);
         }
         tmpArray = this._version2ActivityListMap[version];
         tmpArray.sortOn(["index"],[Array.NUMERIC]);
      }
      
      private function checkXmlIsOnline(param1:XML) : Boolean
      {
         if(param1.@online != undefined && param1.@name != undefined)
         {
            return param1.@online == "true";
         }
         return true;
      }
      
      private function checkXmlWithMultiLogic(param1:XML) : String
      {
         var xml:XML = param1;
         var convertSuffixArray:Function = function(param1:String):Array
         {
            var str:String = null;
            var stack:Array = null;
            var buff:Array = null;
            var suffixArr:Array = null;
            var c:String = null;
            var infixExp:String = param1;
            var checkEnd:Function = function(param1:int, param2:String = null):void
            {
               if(param2 != null)
               {
                  (buff[0] as Array).push(param2);
               }
               if(param1 == 0)
               {
                  clearBuff(buff,suffixArr);
                  while(stack.length > 0)
                  {
                     suffixArr.push(stack.pop());
                  }
               }
            };
            stack = [];
            buff = [[]];
            suffixArr = [];
            var i:int = infixExp.length - 1;
            while(i >= 0)
            {
               c = infixExp.charAt(i);
               switch(c)
               {
                  case " ":
                     checkEnd(i);
                     break;
                  case ")":
                     stack.push(c);
                     break;
                  case "(":
                     clearBuff(buff,suffixArr);
                     while((str = stack.pop()) != ")")
                     {
                        suffixArr.push(str);
                     }
                     checkEnd(i);
                     break;
                  case "R":
                     if(Boolean(nextIs(infixExp,i,"O")))
                     {
                        clearBuff(buff,suffixArr);
                        stack.push("OR");
                        i--;
                     }
                     else
                     {
                        checkEnd(i,c);
                     }
                     break;
                  case "D":
                     if(Boolean(nextIs(infixExp,i,"NA")))
                     {
                        clearBuff(buff,suffixArr);
                        stack.push("AND");
                        i -= 2;
                     }
                     else
                     {
                        checkEnd(i,c);
                     }
                     break;
                  default:
                     checkEnd(i,c);
               }
               i--;
            }
            return suffixArr;
         };
         var nextIs:Function = function(param1:String, param2:int, param3:String):Boolean
         {
            var _loc5_:int = 0;
            var _loc4_:int = 0;
            while(_loc4_ < param3.length)
            {
               _loc5_ = param2 - _loc4_ - 1;
               if(_loc5_ < 0)
               {
                  return false;
               }
               if(param1.charAt(_loc5_) != param3.charAt(_loc4_))
               {
                  return false;
               }
               _loc4_++;
            }
            return true;
         };
         var clearBuff:Function = function(param1:Array, param2:Array):void
         {
            if((param1[0] as Array).length > 0)
            {
               param2.push((param1[0] as Array).reverse().join(""));
               param1[0] = [];
            }
         };
         var computeAll:Function = function(param1:Array):Boolean
         {
            var _loc3_:String = null;
            var _loc4_:Boolean = false;
            var _loc5_:Boolean = false;
            var _loc2_:Array = [];
            while(param1.length > 0)
            {
               switch(_loc3_ = param1.shift())
               {
                  case "AND":
                     _loc4_ = _loc2_.pop();
                     _loc5_ = _loc2_.pop();
                     _loc2_.push(_loc4_ && _loc5_);
                     break;
                  case "OR":
                     _loc4_ = _loc2_.pop();
                     _loc5_ = _loc2_.pop();
                     _loc2_.push(_loc4_ || _loc5_);
                     break;
                  default:
                     _loc2_.push(compute(_loc3_));
               }
            }
            return _loc2_[0];
         };
         var compute:Function = function(param1:String):Boolean
         {
            var _loc3_:String = null;
            var _loc4_:String = null;
            var _loc5_:String = null;
            var _loc6_:Array = null;
            var _loc2_:Array = param1.match(/(.+)([!=><]=|>|<)(.+)/);
            if(_loc2_ == null)
            {
               throw new Error("Invalid exp: " + param1);
            }
            _loc4_ = _loc2_[3];
            _loc5_ = _loc2_[2];
            switch(_loc2_[1])
            {
               case "serverIp":
                  _loc3_ = ServerClient.instance.serverIP.toString();
                  break;
               case "debug":
                  _loc3_ = ConfigReader.instance.debug.toString();
                  break;
               case "date":
                  _loc3_ = DateUtil.getServerTimeInMS().toString();
                  break;
               default:
                  throw new Error("No config for name: " + _loc2_[1]);
            }
            _loc6_ = _loc4_.match(/\$(.+)\[(.+)\]/);
            if(_loc6_ != null)
            {
               switch(_loc6_[1])
               {
                  case "DATE":
                     _loc4_ = DateUtil.parseDate(_loc6_[2]).getTime().toString();
                     break;
                  default:
                     throw new Error("No config for pre handler name: " + _loc6_[1]);
               }
            }
            switch(_loc5_)
            {
               case "==":
                  return _loc3_ == _loc4_;
               case "!=":
                  return _loc3_ != _loc4_;
               case ">=":
                  return Number(_loc3_) >= Number(_loc4_);
               case "<=":
                  return Number(_loc3_) <= Number(_loc4_);
               case ">":
                  return Number(_loc3_) > Number(_loc4_);
               case "<":
                  return Number(_loc3_) < Number(_loc4_);
               default:
                  throw new Error("Invalid operator: " + _loc4_);
            }
         };
         if(xml.@logic == undefined)
         {
            return MULTI_LOGIC_NOT_EFFECTIVE;
         }
         if(xml.@logicOnlyForDebug != undefined && xml.@logicOnlyForDebug == "true")
         {
            if(!ConfigReader.instance.debug)
            {
               return MULTI_LOGIC_NOT_EFFECTIVE;
            }
         }
         return computeAll(convertSuffixArray(xml.@logic)) ? MULTI_LOGIC_EFFECTIVE : MULTI_LOGIC_DENIED;
      }
      
      private function deleteByKey(param1:String, param2:Object) : void
      {
         var _loc3_:Array = null;
         var _loc4_:int = 0;
         if(param2 is Array)
         {
            _loc3_ = param2 as Array;
            _loc4_ = 0;
            while(_loc4_ < _loc3_.length)
            {
               if(_loc3_[_loc4_] is NewActivityConfigInfo && (_loc3_[_loc4_] as NewActivityConfigInfo).activityName == param1)
               {
                  _loc3_.splice(_loc4_,1);
                  break;
               }
               _loc4_++;
            }
            return;
         }
         if(param2[param1] != undefined && param2[param1] != null)
         {
            delete param2[param1];
         }
      }
      
      public function setActOnlineState(param1:String, param2:Boolean) : void
      {
         this._onlineState[param1] = param2;
      }
      
      public function getActivityByName(param1:String, param2:Boolean = true) : NewActivityConfigInfo
      {
         var _loc3_:String = null;
         if(false && this._onlineState.hasOwnProperty(param1))
         {
            if(Boolean(this._onlineState[param1]) && this._allActivityMap.hasOwnProperty(param1))
            {
               return this._allActivityMap[param1];
            }
            if(!param2)
            {
               throw new Error("没有该活动名字：" + param1);
            }
            if(ActUtil.isDebug())
            {
               NewDialog.showFailMessage("相关活动已下线" + param1);
            }
            else
            {
               NewDialog.showFailMessage("相关活动已下线");
            }
         }
         if(this._allActivityMap.hasOwnProperty(param1))
         {
            return this._allActivityMap[param1];
         }
         if(this._referencesMap.hasOwnProperty(param1))
         {
            for each(_loc3_ in this._referencesMap[param1])
            {
               if(this._allActivityMap.hasOwnProperty(_loc3_))
               {
                  return this._allActivityMap[_loc3_];
               }
            }
         }
         if(param2)
         {
            if(ActUtil.isDebug())
            {
               NewDialog.showFailMessage("该活动已下线" + param1);
            }
            else
            {
               NewDialog.showFailMessage("该活动已下线");
            }
            return null;
         }
         throw new Error("没有该活动名字：" + param1);
      }
      
      public function getAcitivyListBySceneName(param1:String) : Array
      {
         if(this._sceneActivityMap.hasOwnProperty(param1))
         {
            return this._sceneActivityMap[param1];
         }
         return [];
      }
      
      public function getAllWorldAcivityList() : Array
      {
         return this._allSceneActivtyList;
      }
      
      public function getSceneObjectListBySceneName(param1:String) : Array
      {
         var arr:Array = null;
         var finalArr:Array = null;
         var sceneName:String = param1;
         if(this._allSceneObjectMapBySceneName.hasOwnProperty(sceneName))
         {
            arr = this._allSceneObjectMapBySceneName[sceneName];
            finalArr = arr.filter(function(param1:NewActivitySceneObjectInfo, ... rest):*
            {
               return !checkIsInVersionDelayClose(param1);
            });
            return finalArr;
         }
         return [];
      }
      
      public function getCurrentVersion() : String
      {
         if(this._currentVersionCache == null)
         {
            this._currentVersionCache = this.getCurrentVersionP();
         }
         return this._currentVersionCache;
      }
      
      private function getCurrentVersionP() : String
      {
         var _loc3_:* = undefined;
         var _loc4_:int = 0;
         var _loc5_:String = null;
         var _loc1_:Array = [];
         var _loc2_:Object = NewActivityConfigReader.instance.version2ActivityListMap;
         for(_loc3_ in _loc2_)
         {
            if(_loc3_ != NewActivityConfigInfo.VersionDefault)
            {
               _loc1_.push(_loc3_);
            }
         }
         _loc1_.sort(Array.DESCENDING);
         _loc4_ = 0;
         while(_loc4_ < _loc1_.length)
         {
            _loc5_ = _loc1_[_loc4_];
            if(DateUtil.getServerTimeInMS() > DateUtil.parseDate(_loc5_).getTime())
            {
               return _loc5_;
            }
            _loc4_++;
         }
         return _loc1_[0];
      }
      
      private function checkIsInVersionDelayClose(param1:NewActivitySceneObjectInfo) : Boolean
      {
         var _loc3_:String = null;
         var _loc4_:String = null;
         var _loc2_:String = param1.name;
         if(param1.startTime)
         {
            _loc3_ = param1.startTime;
            _loc4_ = this.getCurrentVersion();
            if(_loc3_.indexOf(":") == -1 && DateUtil.parseDate(_loc3_).getTime() > DateUtil.parseDate(_loc4_).getTime())
            {
               return DateUtil.isRegardAsYesterday();
            }
            return false;
         }
         return false;
      }
      
      public function getSceneObjectInfoByName(param1:String) : NewActivitySceneObjectInfo
      {
         if(!this._allSceneObjectMapByName.hasOwnProperty(param1))
         {
            return null;
         }
         return this._allSceneObjectMapByName[param1];
      }
      
      public function get version2ActivityListMap() : Object
      {
         return this._version2ActivityListMap;
      }
      
      public function get allActivityMap() : Object
      {
         return this._allActivityMap;
      }
      
      public function flushError() : void
      {
         var _loc1_:Error = null;
         if(this._duplicatedError != null)
         {
            _loc1_ = this._duplicatedError;
            this._duplicatedError = null;
            throw _loc1_;
         }
      }
      
      public function checkActIsBlocked(param1:String) : Boolean
      {
         return this._allBlockedActivityMap.hasOwnProperty(param1) && Boolean(this._allBlockedActivityMap[param1]["isBlocked"]);
      }
      
      public function getBlockDesc(param1:String) : String
      {
         return this._allBlockedActivityMap.hasOwnProperty(param1) ? this._allBlockedActivityMap[param1]["hintMessage"] : "";
      }
      
      private function debugTrace(param1:*) : void
      {
         if(DEBUG_TRACE_ENABLED)
         {
            if(!(param1 is String))
            {
               if(param1 is Function)
               {
               }
            }
         }
      }
   }
}

