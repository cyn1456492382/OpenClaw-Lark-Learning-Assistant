# CNN模型调试分析

## 问题代码分析

这是一个典型的CNN模型实现，其中包含多个常见错误：

### 主要错误列表：

1. **缺少展平操作**：在最后一个卷积层后直接连接全连接层，而没有将多维张量展平为一维
2. **池化层参数缺失**：F.max_pool2d(x)调用缺少kernel_size参数
3. **维度计算错误**：由于上述问题导致后续维度无法正确计算

### 错误代码片段：
```python
x = F.max_pool2d(x)  # 缺少参数
# ...
x = self.fc1(x)      # 没有展平，直接传入全连接层
```

## 正确的实现方式

```python
import torch
import torch.nn as nn
import torch.nn.functional as F

class CorrectCNN(nn.Module):
    def __init__(self, num_classes=10):
        super(CorrectCNN, self).__init__()
        # 卷积层定义
        self.conv1 = nn.Conv2d(3, 16, 3)
        self.conv2 = nn.Conv2d(16, 32, 3)
        self.conv3 = nn.Conv2d(32, 64, 3)

        # 全连接层
        self.fc1 = nn.Linear(64 * 4 * 4, 128)  # 注意这里需要计算正确的维度
        self.fc2 = nn.Linear(128, num_classes)

    def forward(self, x):
        # 前向传播
        x = F.max_pool2d(F.relu(self.conv1(x)), kernel_size=2)
        x = F.max_pool2d(F.relu(self.conv2(x)), kernel_size=2)
        x = F.max_pool2d(F.relu(self.conv3(x)), kernel_size=2)
        
        # 正确的展平操作
        x = x.view(x.size(0), -1)  # 展平为(batch_size, features)
        x = F.relu(self.fc1(x))
        x = self.fc2(x)
        return x
```

## 调试技巧

1. **打印中间层输出形状**：在每个关键节点打印x.shape
2. **使用torchsummary**：可以快速查看网络结构和参数
3. **逐步测试**：逐层验证每一层的输出维度