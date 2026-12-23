// LATER: decompiled from the live play.swf (the 2014 copy is lost), taken by tools/gen_core.py.
package mmo.play.scene.pathfinder
{
   import flash.geom.Point;
   
   public class PathFinder
   {
      
      private static var _instance:PathFinder;
      
      private static const DIR_X:Vector.<int> = Vector.<int>([1,0,-1,0,1,-1,-1,1]);
      
      private static const DIR_Y:Vector.<int> = Vector.<int>([0,1,0,-1,1,1,-1,-1]);
      
      private static const DIR_V:Vector.<int> = Vector.<int>([10,10,10,10,14,14,14,14]);
      
      private static var DEFAULT_MASK_ADD:int = 1048576;
      
      private static var MAX_MASK:int = 2000000000;
      
      private static var MASK:int = 0;
      
      private var _openX:Vector.<int>;
      
      private var _openY:Vector.<int>;
      
      private var _openHead:int;
      
      private var _openTail:int;
      
      private var _map:Vector.<Vector.<int>>;
      
      private var _backupMap:Vector.<Vector.<int>>;
      
      private var _mask:int;
      
      private var _xLen:int;
      
      private var _yLen:int;
      
      private var _startX:int;
      
      private var _startY:int;
      
      private var _endX:int;
      
      private var _endY:int;
      
      private var _startPixelX:Number;
      
      private var _startPixelY:Number;
      
      private var _endPixelX:Number;
      
      private var _endPixelY:Number;
      
      private var _dividedGridSize:Number;
      
      private var _gridSize:int;
      
      public function PathFinder()
      {
         super();
      }
      
      public static function get instance() : PathFinder
      {
         if(_instance == null)
         {
            _instance = new PathFinder();
         }
         return _instance;
      }
      
      public function setMap(param1:Vector.<Vector.<int>>, param2:int) : void
      {
         this._gridSize = param2;
         this._dividedGridSize = 1 / param2;
         this._xLen = param1.length;
         this._yLen = param1[0].length;
         this._openX = new Vector.<int>(this._xLen * this._yLen,true);
         this._openY = new Vector.<int>(this._xLen * this._yLen,true);
         this._backupMap = param1;
         this._map = this._backupMap.concat();
         var _loc3_:int = 0;
         while(_loc3_ < this._xLen)
         {
            this._map[_loc3_] = this._backupMap[_loc3_].concat();
            _loc3_++;
         }
         this._mask = 0;
      }
      
      public function searchnearpoint(param1:Number, param2:Number) : Point
      {
         var _loc11_:int = 0;
         var _loc12_:int = 0;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc3_:int = int(param1 * this._dividedGridSize + 0.5);
         var _loc4_:int = int(param2 * this._dividedGridSize + 0.5);
         if(this.findpoint(_loc3_,_loc4_))
         {
            return new Point(param1,param2);
         }
         var _loc5_:int = 1;
         var _loc6_:Point = new Point();
         var _loc7_:Point = new Point();
         var _loc8_:Point = new Point();
         var _loc9_:Point = new Point();
         var _loc10_:* = 0;
         loop0:
         while(_loc10_ < 3)
         {
            _loc6_.x = _loc3_ - _loc5_;
            _loc6_.y = _loc4_ - _loc5_;
            _loc7_.x = _loc3_ + _loc5_;
            _loc7_.y = _loc4_ - _loc5_;
            _loc8_.x = _loc3_ - _loc5_;
            _loc8_.y = _loc4_ + _loc5_;
            _loc9_.x = _loc3_ + _loc5_;
            _loc9_.y = _loc4_ + _loc5_;
            _loc11_ = _loc6_.x;
            while(_loc11_ <= _loc7_.x)
            {
               if(this.findpoint(_loc11_,_loc6_.y))
               {
                  return new Point(_loc11_ * this._gridSize,_loc6_.y * this._gridSize);
               }
               _loc11_++;
            }
            _loc12_ = _loc7_.y;
            while(_loc12_ <= _loc9_.y)
            {
               if(this.findpoint(_loc9_.x,_loc12_))
               {
                  return new Point(_loc9_.x * this._gridSize,_loc12_ * this._gridSize);
               }
               _loc12_++;
            }
            _loc13_ = _loc9_.x;
            while(_loc13_ >= _loc8_.x)
            {
               if(this.findpoint(_loc13_,_loc9_.y))
               {
                  return new Point(_loc13_ * this._gridSize,_loc9_.y * this._gridSize);
               }
               _loc13_--;
            }
            _loc14_ = _loc8_.y;
            while(true)
            {
               if(_loc14_ < _loc6_.y)
               {
                  _loc5_++;
                  _loc10_++;
                  continue loop0;
               }
               if(this.findpoint(_loc8_.x,_loc14_))
               {
                  break;
               }
               _loc14_--;
            }
            return new Point(_loc8_.x * this._gridSize,_loc14_ * this._gridSize);
         }
         return new Point(param1,param2);
      }
      
      public function findpoint(param1:int, param2:int) : Boolean
      {
         var _loc3_:int = param1;
         var _loc4_:int = param2;
         if(_loc3_ >= 0 && _loc4_ >= 0 && _loc3_ < this._backupMap.length && _loc4_ < this._backupMap[_loc3_].length && this._backupMap[_loc3_][_loc4_] == 0)
         {
            return true;
         }
         return false;
      }
      
      public function validatePointIsInUnMovableArea(param1:Point) : Boolean
      {
         var _loc2_:Point = this.gridThePoint(param1);
         return this.findpoint(_loc2_.x,_loc2_.y);
      }
      
      private function gridThePoint(param1:Point) : Point
      {
         var _loc2_:int = int(param1.x * this._dividedGridSize + 0.5);
         var _loc3_:int = int(param1.y * this._dividedGridSize + 0.5);
         return new Point(_loc2_,_loc3_);
      }
      
      public function search(param1:Number, param2:Number, param3:Number, param4:Number) : Vector.<Point>
      {
         this._startPixelX = param1;
         this._startPixelY = param2;
         this._endPixelX = param3;
         this._endPixelY = param4;
         this._startX = int(param1 * this._dividedGridSize + 0.5);
         this._startY = int(param2 * this._dividedGridSize + 0.5);
         this._endX = int(param3 * this._dividedGridSize + 0.5);
         this._endY = int(param4 * this._dividedGridSize + 0.5);
         if(this._endX < 0 || this._endY < 0 || this._endX >= this._backupMap.length || this._endY >= this._backupMap[this._endX].length || this._backupMap[this._endX][this._endY] == 1)
         {
            return null;
         }
         var _loc5_:Vector.<Point> = null;
         if(this.canLine(param1,param2,param3,param4))
         {
            return Vector.<Point>([new Point(param3,param4)]);
         }
         this.initPath();
         if(this.searchPath())
         {
            _loc5_ = this.getPath();
            _loc5_ = this.mergeAdjacentPath(_loc5_);
            this.revertPath(_loc5_);
            this.reducePath(_loc5_);
         }
         return _loc5_;
      }
      
      public function getCutPoints(param1:Point, param2:Point, param3:Number) : Vector.<Point>
      {
         var _loc12_:Point = null;
         var _loc4_:Vector.<Point> = new Vector.<Point>();
         var _loc5_:Number = Point.distance(param1,param2);
         var _loc6_:int = Math.round(_loc5_ / param3);
         var _loc7_:Number = _loc5_ / _loc6_;
         var _loc8_:Number = Math.atan2(param2.y - param1.y,param2.x - param1.x);
         var _loc9_:Number = _loc7_ * Math.cos(_loc8_);
         var _loc10_:Number = _loc7_ * Math.sin(_loc8_);
         var _loc11_:int = 1;
         while(_loc11_ < _loc6_)
         {
            _loc12_ = new Point(param1.x + _loc11_ * _loc9_,param1.y + _loc11_ * _loc10_);
            _loc4_.push(this.getRoundPoint(_loc12_));
            _loc11_++;
         }
         _loc4_.push(this.getRoundPoint(param2));
         return _loc4_;
      }
      
      private function initPath() : void
      {
         var _loc1_:int = 0;
         this._openHead = 0;
         this._openTail = 0;
         MASK += DEFAULT_MASK_ADD;
         if(MASK > MAX_MASK)
         {
            MASK = 0;
            this._map = this._backupMap.concat();
            _loc1_ = 0;
            while(_loc1_ < this._xLen)
            {
               this._map[_loc1_] = this._backupMap[_loc1_].concat();
               _loc1_++;
            }
         }
      }
      
      private function searchPath() : Boolean
      {
         var _loc1_:int = 0;
         var _loc2_:int = 0;
         var _loc3_:int = 0;
         var _loc4_:int = 0;
         var _loc5_:int = 0;
         if(this._startX >= this._xLen || this._startY >= this._yLen || this._endX >= this._xLen || this._endY >= this._yLen)
         {
            return false;
         }
         this._map[this._endX][this._endY] = MASK;
         this._openX[this._openTail] = this._endX;
         this._openY[this._openTail] = this._endY;
         ++this._openTail;
         while(this._openHead < this._openTail)
         {
            _loc1_ = this._openX[this._openHead];
            _loc2_ = this._openY[this._openHead];
            ++this._openHead;
            _loc3_ = 0;
            while(_loc3_ < 8)
            {
               _loc4_ = _loc1_ + DIR_X[_loc3_];
               _loc5_ = _loc2_ + DIR_Y[_loc3_];
               if(!(_loc4_ < 0 || _loc4_ >= this._xLen || _loc5_ < 0 || _loc5_ >= this._yLen))
               {
                  if(!(this._map[_loc4_][_loc5_] == 1 || this._map[_loc4_][_loc5_] >= MASK))
                  {
                     this._map[_loc4_][_loc5_] = this._map[_loc1_][_loc2_] + DIR_V[_loc3_];
                     this._openX[this._openTail] = _loc4_;
                     this._openY[this._openTail] = _loc5_;
                     ++this._openTail;
                     if(_loc4_ == this._startX && _loc5_ == this._startY)
                     {
                        return true;
                     }
                  }
               }
               _loc3_++;
            }
         }
         return false;
      }
      
      private function getPath() : Vector.<Point>
      {
         var _loc5_:int = 0;
         var _loc6_:int = 0;
         var _loc7_:int = 0;
         var _loc8_:int = 0;
         var _loc9_:int = 0;
         var _loc10_:int = 0;
         var _loc1_:Vector.<Point> = new Vector.<Point>();
         _loc1_.push(new Point(this._startX,this._startY));
         var _loc2_:int = this._startX;
         var _loc3_:int = this._startY;
         var _loc4_:int = 0;
         while((_loc2_ != this._endX || _loc3_ != this._endY) && _loc4_ < 600)
         {
            _loc5_ = 2100000000;
            _loc6_ = -1;
            _loc7_ = -1;
            _loc8_ = 0;
            while(_loc8_ < 8)
            {
               _loc9_ = _loc2_ + PathFinder.DIR_X[_loc8_];
               _loc10_ = _loc3_ + PathFinder.DIR_Y[_loc8_];
               if(!(_loc9_ < 0 || _loc9_ >= this._xLen || _loc10_ < 0 || _loc10_ >= this._yLen))
               {
                  if(_loc9_ == this._endX && _loc10_ == this._endY)
                  {
                     _loc6_ = _loc9_;
                     _loc7_ = _loc10_;
                     break;
                  }
                  if(!(this._map[_loc9_][_loc10_] <= 1 || this._map[_loc9_][_loc10_] <= MASK))
                  {
                     if(this._map[_loc9_][_loc10_] < _loc5_)
                     {
                        _loc5_ = this._map[_loc9_][_loc10_];
                        _loc6_ = _loc9_;
                        _loc7_ = _loc10_;
                     }
                  }
               }
               _loc8_++;
            }
            if(_loc6_ < 0)
            {
               break;
            }
            _loc2_ = _loc6_;
            _loc3_ = _loc7_;
            _loc1_.push(new Point(_loc6_,_loc7_));
            _loc4_++;
         }
         return _loc1_;
      }
      
      private function mergeAdjacentPath(param1:Vector.<Point>) : Vector.<Point>
      {
         var _loc5_:Point = null;
         var _loc2_:Vector.<Point> = new Vector.<Point>(param1.length,false);
         var _loc3_:int = 0;
         _loc2_[_loc3_++] = param1[0];
         var _loc4_:int = 1;
         while(_loc4_ < param1.length - 1)
         {
            _loc5_ = _loc2_[_loc3_ - 1];
            if(param1[_loc4_ + 1].x - param1[_loc4_].x != param1[_loc4_].x - _loc5_.x || param1[_loc4_ + 1].y - param1[_loc4_].y != param1[_loc4_].y - _loc5_.y)
            {
               _loc2_[_loc3_++] = param1[_loc4_];
            }
            _loc4_++;
         }
         _loc2_[_loc3_++] = param1[param1.length - 1];
         _loc2_.length = _loc3_;
         return _loc2_;
      }
      
      private function revertPath(param1:Vector.<Point>) : void
      {
         var _loc2_:int = 0;
         var _loc3_:int = int(param1.length);
         while(_loc2_ < _loc3_)
         {
            param1[_loc2_].x *= this._gridSize;
            param1[_loc2_].y *= this._gridSize;
            _loc2_++;
         }
      }
      
      private function getRoundPoint(param1:Point) : Point
      {
         return new Point(Math.round(param1.x),Math.round(param1.y));
      }
      
      private function reducePath(param1:Vector.<Point>) : void
      {
         param1.shift();
         if(param1.length > 0)
         {
            param1.pop();
         }
         param1.push(new Point(this._endPixelX,this._endPixelY));
         if(param1.length == 1)
         {
            return;
         }
         var _loc2_:int = 1;
         var _loc3_:Number = this._startPixelX;
         var _loc4_:Number = this._startPixelY;
         while(_loc2_ < param1.length)
         {
            if(this.canLine(_loc3_,_loc4_,param1[_loc2_].x,param1[_loc2_].y))
            {
               param1.splice(_loc2_ - 1,1);
            }
            else
            {
               _loc2_++;
               _loc3_ = param1[_loc2_ - 1].x;
               _loc4_ = param1[_loc2_ - 1].y;
            }
         }
      }
      
      private function canLine(param1:Number, param2:Number, param3:Number, param4:Number) : Boolean
      {
         var _loc11_:Number = NaN;
         var _loc12_:Number = NaN;
         var _loc13_:int = 0;
         var _loc14_:int = 0;
         var _loc5_:Number = param3 - param1;
         var _loc6_:Number = param4 - param2;
         var _loc7_:Number = Math.sqrt(_loc5_ * _loc5_ + _loc6_ * _loc6_);
         var _loc8_:int = _loc7_ / this._gridSize * 2;
         var _loc9_:Number = this._gridSize / _loc7_ * 0.5;
         var _loc10_:int = 0;
         while(_loc10_ < _loc8_)
         {
            _loc11_ = (_loc5_ * _loc10_ * _loc9_ + param1) * this._dividedGridSize;
            _loc12_ = (_loc6_ * _loc10_ * _loc9_ + param2) * this._dividedGridSize;
            _loc13_ = int(_loc11_);
            _loc14_ = int(_loc12_);
            if(_loc13_ >= this._backupMap.length || _loc14_ >= this._backupMap[_loc13_].length || this._backupMap[_loc13_][_loc14_] == 1)
            {
               return false;
            }
            _loc10_++;
         }
         return true;
      }
   }
}

