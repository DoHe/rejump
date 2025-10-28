import torch

if torch.cuda.is_available():
    device = torch.device("cuda")
    print("CUDA is available. GPU will be used.")
else:
    device = torch.device("cpu")
    print("CUDA is not available. CPU will be used.")

# Rest of your code goes here, using the 'device' variable to specify the device for computations
